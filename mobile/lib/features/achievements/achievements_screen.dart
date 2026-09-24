import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:why_not/core/constants/api_constants.dart';
import 'package:why_not/core/network/api_exception.dart';
import 'package:why_not/core/theme/app_colors.dart';
import 'package:why_not/core/utils/labels.dart';
import 'package:why_not/features/session/session_controller.dart';
import 'package:why_not/shared/models/models.dart';
import 'package:why_not/shared/widgets/common.dart';

const _rankSteps = [1, 5, 10, 15, 20];

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  List<AchievementModel> _items = [];
  List<PublicUser> _board = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = ref.read(apiProvider);
      final results = await Future.wait([
        api.achievements(),
        api.exploreUsers(),
      ]);
      if (!mounted) return;
      final board = List<PublicUser>.from(results[1] as List<PublicUser>)
        ..sort((a, b) {
          final byXp = b.xp.compareTo(a.xp);
          return byXp != 0 ? byXp : b.level.compareTo(a.level);
        });
      setState(() {
        _items = results[0] as List<AchievementModel>;
        _board = board;
        _loading = false;
        _error = null;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() { _error = error.message; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(sessionProvider).user;
    final unlocked = _items.where((item) => item.unlocked).length;
    final preview = _preview(_items);
    final percent = _items.isEmpty ? 0 : ((unlocked / _items.length) * 100).round();

    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
            : _error != null
                ? ErrorPanel(message: _error!, onRetry: _load)
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final columns = width >= 900 ? 4 : width >= 640 ? 3 : 2;
                      final pad = width >= 640 ? 28.0 : 20.0;
                      return CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(pad, 16, pad, 8),
                            sliver: SliverToBoxAdapter(
                              child: Text(
                                l10n.achievementsTitle,
                                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(pad, 8, pad, 0),
                            sliver: SliverToBoxAdapter(
                              child: _ProgressHeader(unlocked: unlocked, total: _items.length),
                            ),
                          ),
                          if (user != null) ...[
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(pad, 22, pad, 8),
                              sliver: SliverToBoxAdapter(
                                child: Text(l10n.yourRank, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                              ),
                            ),
                            SliverPadding(
                              padding: EdgeInsets.symmetric(horizontal: pad),
                              sliver: SliverToBoxAdapter(child: _RankPanel(user: user)),
                            ),
                          ],
                          if (_board.isNotEmpty) ...[
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(pad, 22, pad, 8),
                              sliver: SliverToBoxAdapter(
                                child: Text(l10n.leaderboard, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                              ),
                            ),
                            SliverPadding(
                              padding: EdgeInsets.symmetric(horizontal: pad),
                              sliver: SliverToBoxAdapter(
                                child: _Leaderboard(players: _board.take(8).toList(), meId: user?.id),
                              ),
                            ),
                          ],
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(pad, 22, pad, 8),
                            sliver: SliverToBoxAdapter(
                              child: Text(l10n.achievementsTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                            ),
                          ),
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(pad, 0, pad, 28),
                            sliver: SliverGrid(
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisExtent: width < 380 ? 168 : 156,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  if (index == preview.length) {
                                    return _SeeAllTile(
                                      percent: percent,
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute<void>(builder: (_) => _AllAchievementsPage(items: _items)),
                                      ),
                                    );
                                  }
                                  return _TrophyTile(item: preview[index]);
                                },
                                childCount: preview.length + 1,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.unlocked, required this.total});
  final int unlocked;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1A1A1A), Color(0xFF0C0C0C)]),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.emoji_events_rounded, color: AppColors.accent, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.achievementsCount(unlocked, total), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                XpBar(current: unlocked, total: total == 0 ? 1 : total),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RankPanel extends StatelessWidget {
  const _RankPanel({required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final next = l10n.nextRankLevel(user.level);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.military_tech_rounded, color: AppColors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.rankName(user.level), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(
                      next == null ? l10n.rankMax : l10n.nextRank(l10n.rankNameAt(next), next),
                      style: const TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final level in _rankSteps)
                _RankChip(
                  label: l10n.rankNameAt(level),
                  reached: user.level >= level,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RankChip extends StatelessWidget {
  const _RankChip({required this.label, required this.reached});
  final String label;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: reached ? AppColors.accent.withValues(alpha: 0.14) : AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: reached ? AppColors.accent.withValues(alpha: 0.45) : AppColors.line),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: reached ? AppColors.accent : AppColors.muted,
        ),
      ),
    );
  }
}

class _Leaderboard extends StatelessWidget {
  const _Leaderboard({required this.players, this.meId});
  final List<PublicUser> players;
  final String? meId;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          for (var i = 0; i < players.length; i++) ...[
            _BoardRow(place: i + 1, player: players[i], mine: players[i].id == meId),
            if (i != players.length - 1) const Divider(height: 1, color: AppColors.line),
          ],
        ],
      ),
    );
  }
}

class _BoardRow extends StatelessWidget {
  const _BoardRow({required this.place, required this.player, required this.mine});
  final int place;
  final PublicUser player;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final photo = resolveMedia(player.avatarUrl);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: Text(
              '$place',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: place <= 3 ? AppColors.accent : AppColors.muted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.surfaceHigh,
            backgroundImage: photo == null ? null : NetworkImage(photo),
            child: photo == null
                ? Text((player.firstName.isEmpty ? 'W' : player.firstName[0]).toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.firstName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w700, color: mine ? AppColors.accent : AppColors.white),
                ),
                Text(
                  l10n.rankName(player.level),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          Text('${player.xp}', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 13)),
        ],
      ),
    );
  }
}

class _TrophyTile extends StatelessWidget {
  const _TrophyTile({required this.item});
  final AchievementModel item;

  @override
  Widget build(BuildContext context) {
    final on = item.unlocked;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: on ? AppColors.accent.withValues(alpha: 0.45) : AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: on ? AppColors.accent.withValues(alpha: 0.16) : AppColors.surfaceHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(categoryIcon(item.icon), size: 18, color: on ? AppColors.accent : AppColors.muted),
              ),
              const Spacer(),
              if (on) const Icon(Icons.check_circle_rounded, color: AppColors.accent, size: 16),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, height: 1.2, color: on ? AppColors.white : AppColors.muted),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              item.legends.isEmpty ? item.description : item.legends.join(' · '),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.muted, fontSize: 11, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

List<AchievementModel> _preview(List<AchievementModel> items) {
  const highlights = ['streak-30', 'missoes-100', 'streak-100', 'streak-500', 'pioneiros-500'];
  final picked = <AchievementModel>[];
  for (final item in items.where((item) => item.unlocked)) {
    if (picked.length >= 3) break;
    picked.add(item);
  }
  for (final slug in highlights) {
    if (picked.length >= 5) break;
    for (final item in items) {
      if (item.slug == slug && picked.every((entry) => entry.slug != slug)) picked.add(item);
    }
  }
  if (picked.length < 5) {
    for (final item in items) {
      if (picked.length >= 5) break;
      if (picked.every((entry) => entry.slug != item.slug)) picked.add(item);
    }
  }
  return picked;
}

class _SeeAllTile extends StatelessWidget {
  const _SeeAllTile({required this.percent, required this.onTap});
  final int percent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.accent.withValues(alpha: 0.7)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.grid_view_rounded, size: 18, color: AppColors.background),
              ),
              const Spacer(),
              Text('$percent%', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.accent)),
              const SizedBox(height: 2),
              Text(l10n.seeAllAchievements, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}

class _AllAchievementsPage extends StatefulWidget {
  const _AllAchievementsPage({required this.items});
  final List<AchievementModel> items;

  @override
  State<_AllAchievementsPage> createState() => _AllAchievementsPageState();
}

class _AllAchievementsPageState extends State<_AllAchievementsPage> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unlocked = widget.items.where((item) => item.unlocked).length;
    final percent = widget.items.isEmpty ? 0 : ((unlocked / widget.items.length) * 100).round();
    final legends = widget.items.where((item) => item.exclusive).expand((item) => item.legends).toList();
    final visible = widget.items.where((item) {
      if (_filter == 'done') return item.unlocked;
      if (_filter == 'open') return !item.unlocked;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.seeAllAchievements)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final columns = width >= 900 ? 4 : width >= 640 ? 3 : 2;
          final pad = width >= 640 ? 28.0 : 20.0;
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 12),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.percentDone(percent), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.accent)),
                      const SizedBox(height: 8),
                      Text(l10n.achievementsCount(unlocked, widget.items.length), style: const TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 12),
                      XpBar(current: unlocked, total: widget.items.isEmpty ? 1 : widget.items.length),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        children: [
                          _FilterChip(label: l10n.filterAll, selected: _filter == 'all', onTap: () => setState(() => _filter = 'all')),
                          _FilterChip(label: l10n.filterDone, selected: _filter == 'done', onTap: () => setState(() => _filter = 'done')),
                          _FilterChip(label: l10n.filterOpen, selected: _filter == 'open', onTap: () => setState(() => _filter = 'open')),
                        ],
                      ),
                      if (legends.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Text(l10n.hallTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        for (final name in legends)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(name, style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(pad, 0, pad, 28),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisExtent: 156,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _TrophyTile(item: visible[index]),
                    childCount: visible.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : AppColors.surface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: selected ? AppColors.accent : AppColors.line),
        ),
        child: Text(
          label,
          style: TextStyle(color: selected ? AppColors.background : AppColors.white, fontWeight: FontWeight.w700, fontSize: 12),
        ),
      ),
    );
  }
}
