import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:why_not/core/constants/api_constants.dart';
import 'package:why_not/core/network/api_exception.dart';
import 'package:why_not/core/theme/app_colors.dart';
import 'package:why_not/core/utils/labels.dart';
import 'package:why_not/features/session/session_controller.dart';
import 'package:why_not/shared/models/models.dart';
import 'package:why_not/shared/widgets/common.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  List<PublicUser> _people = [];
  List<MissionModel> _missions = [];
  String _sort = 'hard';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final api = ref.read(apiProvider);
      final people = await api.exploreUsers();
      final page = await api.explore(sort: _sort);
      if (!mounted) return;
      setState(() {
        _people = people;
        _missions = page.items;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() { _error = error.message; _loading = false; });
    }
  }

  Future<void> _changeSort(String sort) async {
    setState(() => _sort = sort);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
            : _error != null
                ? ErrorPanel(message: _error!, onRetry: _load)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                    children: [
                      Text(l10n.exploreTitle, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 22),
                      Text(l10n.explorePeople.toUpperCase(), style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1)),
                      const SizedBox(height: 12),
                      if (_people.isEmpty)
                        Text(l10n.recentEmpty, style: const TextStyle(color: AppColors.muted))
                      else
                        SizedBox(
                          height: 108,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _people.length,
                            separatorBuilder: (_, _) => const SizedBox(width: 12),
                            itemBuilder: (context, index) => _PlayerCard(user: _people[index]),
                          ),
                        ),
                      const SizedBox(height: 28),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _SortChip(label: l10n.exploreHard, selected: _sort == 'hard', onTap: () => _changeSort('hard')),
                            _SortChip(label: l10n.explorePopular, selected: _sort == 'popular', onTap: () => _changeSort('popular')),
                            _SortChip(label: l10n.exploreRated, selected: _sort == 'rated', onTap: () => _changeSort('rated')),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      for (final mission in _missions) ...[
                        _RankedMission(mission: mission, onTap: () => context.push('/mission', extra: mission)),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.accent : AppColors.surface,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            label,
            style: TextStyle(color: selected ? AppColors.background : AppColors.white, fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
      ),
    );
  }
}

class _PlayerCard extends StatelessWidget {
  const _PlayerCard({required this.user});
  final PublicUser user;

  @override
  Widget build(BuildContext context) {
    final photo = resolveMedia(user.avatarUrl);
    return Container(
      width: 88,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.surfaceHigh,
            backgroundImage: photo == null ? null : NetworkImage(photo),
            child: photo == null ? Text((user.firstName.isEmpty ? 'W' : user.firstName[0]).toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700)) : null,
          ),
          const SizedBox(height: 8),
          Text(user.firstName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          Text('Lv ${user.level}', style: const TextStyle(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _RankedMission extends StatelessWidget {
  const _RankedMission({required this.mission, required this.onTap});
  final MissionModel mission;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rating = mission.averageRating;
    return SurfaceCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(l10n.difficultyLabel(mission.difficulty), style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700, fontSize: 12)),
              const Spacer(),
              if (rating != null) ...[
                const Icon(Icons.star_rounded, color: AppColors.accent, size: 16),
                const SizedBox(width: 4),
                Text(rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(mission.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            '${l10n.categoryLabel(mission.categorySlug, mission.categoryName)}  ·  ${l10n.playsCount(mission.completionsCount)}  ·  +${mission.xpReward} XP',
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
