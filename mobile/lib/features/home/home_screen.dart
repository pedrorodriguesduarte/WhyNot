import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:why_not/core/network/api_exception.dart';
import 'package:why_not/core/theme/app_colors.dart';
import 'package:why_not/core/utils/labels.dart';
import 'package:why_not/features/session/session_controller.dart';
import 'package:why_not/shared/models/models.dart';
import 'package:why_not/shared/widgets/common.dart';

const _places = [
  ('street', Icons.directions_walk_rounded),
  ('store', Icons.storefront_outlined),
  ('home', Icons.home_outlined),
  ('cafe', Icons.local_cafe_outlined),
  ('park', Icons.park_outlined),
  ('work', Icons.work_outline_rounded),
  ('campus', Icons.school_outlined),
  ('mall', Icons.shopping_bag_outlined),
  ('transit', Icons.directions_subway_outlined),
  ('restaurant', Icons.restaurant_outlined),
];

const _minuteOptions = [5, 10, 15, 20, 30, 45, 60];

const _fallbackCategories = [
  ('exploracao', Icons.explore_outlined),
  ('fitness', Icons.fitness_center),
  ('social', Icons.groups_outlined),
  ('fotografia', Icons.photo_camera_outlined),
];

enum _QuestOrigin { app, mentor }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  List<MissionModel> _openMissions = [];
  List<CategoryModel> _categories = [];
  List<HistoryItem> _history = [];
  List<AchievementModel> _achievements = [];
  bool _loadingMission = true;
  bool _asking = false;
  bool _offline = false;
  GoRouter? _router;
  String? _path;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.of(context);
    if (!identical(_router, router)) {
      _router?.routerDelegate.removeListener(_onRoute);
      _router = router;
      _path = router.routeInformationProvider.value.uri.path;
      router.routerDelegate.addListener(_onRoute);
    }
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_onRoute);
    super.dispose();
  }

  void _onRoute() {
    final router = _router;
    if (router == null || !mounted) return;
    final path = router.routeInformationProvider.value.uri.path;
    final previous = _path;
    _path = path;
    if (path == '/home' && previous != null && previous != '/home') _load();
  }

  Future<void> _load() async {
    final session = ref.read(sessionProvider);
    setState(() => _offline = session.offline);
    try {
      final api = ref.read(apiProvider);
      final user = await api.me();
      final active = await api.activeMissions();
      ref.read(sessionProvider.notifier).setUser(user);
      if (!mounted) return;
      setState(() {
        _openMissions = active;
        _loadingMission = false;
        _offline = false;
      });
      try {
        final results = await Future.wait([
          api.categories(),
          api.history(),
          api.achievements(),
        ]);
        final categories = results[0] as List<CategoryModel>;
        final history = results[1] as List<HistoryItem>;
        final achievements = results[2] as List<AchievementModel>;
        await ref.read(localCacheProvider).saveHistory(history);
        if (!mounted) return;
        setState(() {
          _categories = categories;
          _history = history;
          _achievements = achievements;
        });
      } on ApiException {
        final cachedHistory = await ref.read(localCacheProvider).readHistory();
        if (!mounted) return;
        if (cachedHistory.isNotEmpty) setState(() => _history = cachedHistory);
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _openMissions = [];
        _loadingMission = false;
        _offline = error.isNetwork;
      });
    }
  }

  Future<void> _openLive(MissionModel mission) async {
    await context.push('/mission', extra: mission);
    if (mounted) _load();
  }

  Future<void> _openRequested(MissionModel mission) async {
    await ref.read(localCacheProvider).saveMission(mission);
    if (!mounted) return;
    setState(() => _openMissions = [mission, ..._openMissions.where((item) => item.assignmentId != mission.assignmentId)]);
    await context.push('/mission', extra: mission);
    if (mounted) _load();
  }

  Future<void> _requestFlow() async {
    final origin = await showModalBottomSheet<_QuestOrigin>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => const _OriginSheet(),
    );
    if (origin == null || !mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;

    if (origin == _QuestOrigin.app) {
      final request = await showModalBottomSheet<(int, String, String)>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        builder: (_) => const _RequestSheet(),
      );
      if (request == null || !mounted) return;
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      setState(() => _asking = true);
      MissionModel? mission;
      try {
        mission = await ref.read(apiProvider).requestMission(minutes: request.$1, place: request.$2, difficulty: request.$3);
      } on ApiException catch (error) {
        if (mounted) showAppMessage(context, error.message);
      } finally {
        if (mounted) setState(() => _asking = false);
      }
      if (mission != null && mounted) await _openRequested(mission);
      return;
    }

    final picked = await showModalBottomSheet<MissionModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => const _MentorSheet(),
    );
    if (picked == null || !mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    setState(() => _asking = true);
    MissionModel? mission;
    try {
      mission = await ref.read(apiProvider).offerMission(picked.id);
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _asking = false);
    }
    if (mission != null && mounted) await _openRequested(mission);
  }

  List<(String, IconData)> get _shortcuts {
    if (_categories.isEmpty) return _fallbackCategories;
    return _categories.take(4).map((item) => (item.slug, categoryIcon(item.icon))).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionProvider).user;
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.accent)));

    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Stack(
        children: [
          const Positioned(
            top: -80,
            right: -60,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Color(0x22C6FF00), blurRadius: 120, spreadRadius: 20)],
                ),
                child: SizedBox(width: 180, height: 180),
              ),
            ),
          ),
          SafeArea(
            child: RefreshIndicator(
              color: AppColors.accent,
              backgroundColor: AppColors.surface,
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 28),
                children: [
                  Row(
                    children: [
                      PlayerAvatar(user: user, size: 56, showLevel: true, onTap: () => context.go('/profile')),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.greetingFor(DateTime.now()),
                              style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    user.firstName,
                                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.05),
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent,
                                    shape: BoxShape.circle,
                                    boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: 0.7), blurRadius: 8)],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text('@${user.username}', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700, fontSize: 13)),
                          ],
                        ),
                      ),
                      _IconOrb(icon: Icons.notifications_none_rounded, onTap: () => context.push('/notifications')),
                    ],
                  ),
                  OfflineBanner(visible: _offline),
                  const SizedBox(height: 22),
                  _ProgressLane(user: user),
                  if (user.mentor.active) ...[
                    const SizedBox(height: 14),
                    _MentorDuty(onOpen: () => context.push('/mentor/reviews')),
                  ],
                  const SizedBox(height: 18),
                  for (final mission in _openMissions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _LiveStrip(mission: mission, onOpen: () => _openLive(mission)),
                    ),
                  if (_loadingMission)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator(color: AppColors.accent)),
                    )
                  else
                    _DropCard(loading: _asking, onOpen: _requestFlow),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      for (final item in _shortcuts)
                        Expanded(
                          child: _CategoryOrb(
                            label: l10n.categoryLabel(item.$1),
                            icon: item.$2,
                            onTap: () => context.go('/explore'),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  _RankCard(
                    user: user,
                    medals: _achievements.where((item) => item.unlocked).take(3).toList(),
                    onOpen: () => context.go('/achievements'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconOrb extends StatelessWidget {
  const _IconOrb({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface,
          border: Border.all(color: AppColors.line),
        ),
        child: Icon(icon, size: 20),
      ),
    );
  }
}

class _ProgressLane extends StatelessWidget {
  const _ProgressLane({required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.surface.withValues(alpha: 0.72),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(l10n.level(user.level), style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w700)),
              const Spacer(),
              Text(
                l10n.xpProgress(formatInt(user.xpIntoLevel), formatInt(user.xpForNextLevel)),
                style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 10),
          XpBar(current: user.xpIntoLevel, total: user.xpForNextLevel),
          const SizedBox(height: 12),
          Row(
            children: [
              _MiniStat(value: formatInt(user.completedMissionsCount), label: l10n.completed),
              const SizedBox(width: 8),
              _MiniStat(value: formatInt(user.createdMissionsCount), label: l10n.created),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        '$value  $label',
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.white),
      ),
    );
  }
}

class _LiveStrip extends StatelessWidget {
  const _LiveStrip({required this.mission, required this.onOpen});
  final MissionModel mission;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF14180A),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: 0.8), blurRadius: 8)],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                mission.reviewStatus == 'PENDING' ? l10n.pendingReviewTitle : mission.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
            Text(l10n.openQuest, style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _MentorDuty extends StatelessWidget {
  const _MentorDuty({required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const Icon(Icons.verified_outlined, color: AppColors.background),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.validateMissions,
                style: const TextStyle(color: AppColors.background, fontWeight: FontWeight.w800),
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, color: AppColors.background, size: 18),
          ],
        ),
      ),
    );
  }
}

class _DropCard extends StatelessWidget {
  const _DropCard({required this.onOpen, required this.loading});
  final VoidCallback onOpen;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 228,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(color: AppColors.accent.withValues(alpha: 0.07), blurRadius: 28, offset: const Offset(0, 12)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF191919), Color(0xFF0A0A0A), Color(0xFF12160A)],
                ),
              ),
              child: SizedBox.expand(),
            ),
            Positioned(
              right: -30,
              top: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              right: 18,
              bottom: 16,
              child: Icon(Icons.bolt_rounded, size: 92, color: Colors.white.withValues(alpha: 0.05)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      l10n.ready,
                      style: const TextStyle(color: AppColors.background, fontSize: 10, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    l10n.heroEmptyTitle,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.15),
                  ),
                  const SizedBox(height: 6),
                  Text(l10n.heroEmptySubtitle, style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.4)),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: loading ? null : onOpen,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.background,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                      textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                    child: loading
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.background))
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l10n.requestMission),
                              const SizedBox(width: 6),
                              const Icon(Icons.arrow_forward_rounded, size: 16),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankCard extends StatelessWidget {
  const _RankCard({required this.user, required this.medals, required this.onOpen});
  final UserModel user;
  final List<AchievementModel> medals;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nextLevel = l10n.nextRankLevel(user.level);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFF161616), Color(0xFF0D0D0D)],
            ),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withValues(alpha: 0.12),
                ),
                child: const Icon(Icons.military_tech_rounded, color: AppColors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.rankName(user.level), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      nextLevel == null ? l10n.rankMax : l10n.nextRank(l10n.rankNameAt(nextLevel), nextLevel),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (medals.isNotEmpty)
                Row(
                  children: [
                    for (final item in medals)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Icon(categoryIcon(item.icon), color: AppColors.accent, size: 18),
                      ),
                  ],
                )
              else
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryOrb extends StatelessWidget {
  const _CategoryOrb({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface,
              border: Border.all(color: AppColors.line),
            ),
            child: Icon(icon, color: AppColors.white, size: 21),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _OriginSheet extends StatelessWidget {
  const _OriginSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 12, 22, 22 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(99)))),
          const SizedBox(height: 20),
          Text(l10n.pickMissionType, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _OriginCard(
            icon: Icons.auto_awesome_rounded,
            title: l10n.sourceAppTitle,
            hint: l10n.sourceAppHint,
            onTap: () => Navigator.of(context).pop(_QuestOrigin.app),
          ),
          const SizedBox(height: 10),
          _OriginCard(
            icon: Icons.school_rounded,
            title: l10n.sourceMentorTitle,
            hint: l10n.sourceMentorHint,
            onTap: () => Navigator.of(context).pop(_QuestOrigin.mentor),
          ),
        ],
      ),
    );
  }
}

class _OriginCard extends StatelessWidget {
  const _OriginCard({required this.icon, required this.title, required this.hint, required this.onTap});
  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceHigh,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppColors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(hint, style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.3)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _MentorSheet extends ConsumerStatefulWidget {
  const _MentorSheet();

  @override
  ConsumerState<_MentorSheet> createState() => _MentorSheetState();
}

class _MentorSheetState extends ConsumerState<_MentorSheet> {
  List<MissionModel>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await ref.read(apiProvider).mentorChallenges();
      if (!mounted) return;
      setState(() => _items = items);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 12, 22, 18 + MediaQuery.paddingOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.72,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(99)))),
            const SizedBox(height: 18),
            Text(l10n.sourceMentorTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(l10n.sourceMentorHint, style: const TextStyle(color: AppColors.muted, height: 1.4)),
            const SizedBox(height: 16),
            Expanded(
              child: _items == null && _error == null
                  ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                  : _error != null
                      ? Center(child: Text(_error!, style: const TextStyle(color: AppColors.muted)))
                      : _items!.isEmpty
                          ? Center(child: Text(l10n.noMentorMissions, style: const TextStyle(color: AppColors.muted)))
                          : ListView.separated(
                              itemCount: _items!.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = _items![index];
                                return Material(
                                  color: AppColors.surfaceHigh,
                                  borderRadius: BorderRadius.circular(18),
                                  child: InkWell(
                                    onTap: () => Navigator.of(context).pop(item),
                                    borderRadius: BorderRadius.circular(18),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(item.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, height: 1.25)),
                                          const SizedBox(height: 10),
                                          Row(
                                            children: [
                                              Text(l10n.minutesCount(item.estimatedMinutes), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                                              const SizedBox(width: 12),
                                              Text(l10n.difficultyLabel(item.difficulty), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                                              const Spacer(),
                                              Text('+${item.xpReward} XP', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 13)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestSheet extends StatefulWidget {
  const _RequestSheet();

  @override
  State<_RequestSheet> createState() => _RequestSheetState();
}

class _RequestSheetState extends State<_RequestSheet> {
  int _minutes = 10;
  String _place = 'street';
  String _difficulty = 'MEDIUM';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final levels = [
      ('EASY', l10n.difficultyEasy),
      ('MEDIUM', l10n.difficultyMid),
      ('HARD', l10n.difficultyHard),
    ];
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.88),
      child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 12, 24, 18 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(99)))),
          const SizedBox(height: 20),
          Text(l10n.sourceAppTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          Text(l10n.pickDifficulty, style: const TextStyle(fontSize: 15, color: AppColors.muted)),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final level in levels)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: level.$1 == 'HARD' ? 0 : 8),
                    child: ChoiceChip(
                      label: SizedBox(width: double.infinity, child: Text(level.$2, textAlign: TextAlign.center)),
                      selected: _difficulty == level.$1,
                      onSelected: (_) => setState(() => _difficulty = level.$1),
                      selectedColor: AppColors.accent,
                      labelStyle: TextStyle(color: _difficulty == level.$1 ? AppColors.background : AppColors.white, fontWeight: FontWeight.w800),
                      backgroundColor: AppColors.surfaceHigh,
                      side: const BorderSide(color: AppColors.line),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Text(l10n.howLong, style: const TextStyle(fontSize: 15, color: AppColors.muted)),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final item in _minuteOptions) ...[
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(l10n.minutesCount(item)),
                      selected: _minutes == item,
                      onSelected: (_) => setState(() => _minutes = item),
                      selectedColor: AppColors.accent,
                      labelStyle: TextStyle(color: _minutes == item ? AppColors.background : AppColors.white, fontWeight: FontWeight.w700),
                      backgroundColor: AppColors.surfaceHigh,
                      side: const BorderSide(color: AppColors.line),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(l10n.whereAreYou, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final place in _places)
                ChoiceChip(
                  avatar: Icon(place.$2, size: 16, color: _place == place.$1 ? AppColors.background : AppColors.white),
                  label: Text(l10n.placeLabel(place.$1)),
                  selected: _place == place.$1,
                  onSelected: (_) => setState(() => _place = place.$1),
                  selectedColor: AppColors.accent,
                  labelStyle: TextStyle(color: _place == place.$1 ? AppColors.background : AppColors.white, fontWeight: FontWeight.w700),
                  backgroundColor: AppColors.surfaceHigh,
                  side: const BorderSide(color: AppColors.line),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                ),
            ],
          ),
          const SizedBox(height: 22),
          WhyNotButton(label: l10n.generateQuest, icon: Icons.arrow_forward_rounded, onPressed: () => Navigator.of(context).pop((_minutes, _place, _difficulty))),
        ],
      ),
      ),
    );
  }
}
