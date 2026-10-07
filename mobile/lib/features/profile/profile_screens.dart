import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:why_not/core/network/api_exception.dart';
import 'package:why_not/core/theme/app_colors.dart';
import 'package:why_not/core/utils/labels.dart';
import 'package:why_not/features/onboarding/onboarding_screen.dart';
import 'package:why_not/features/session/session_controller.dart';
import 'package:why_not/shared/models/models.dart';
import 'package:why_not/shared/widgets/common.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).user;
    if (user == null) return const Scaffold(body: SizedBox.shrink());
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1A1A1A), Color(0xFF0B0B0B)]),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  PlayerAvatar(user: user, size: 84, showLevel: true, onTap: () => _changePhoto(context, ref)),
                  const SizedBox(height: 14),
                  Text(user.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('@${user.username}', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(l10n.rankName(user.level), style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
                  if (user.mentor.active) ...[
                    const SizedBox(height: 10),
                    const MetaChip(label: 'MENTOR'),
                  ],
                  const SizedBox(height: 18),
                  XpBar(current: user.xpIntoLevel, total: user.xpForNextLevel),
                  const SizedBox(height: 8),
                  Text(l10n.xpProgress(formatInt(user.xpIntoLevel), formatInt(user.xpForNextLevel)), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _StatCard(value: formatInt(user.xp), label: 'XP'),
                const SizedBox(width: 10),
                _StatCard(value: '${user.completedMissionsCount}', label: l10n.completedShort),
                const SizedBox(width: 10),
                _StatCard(value: '${user.createdMissionsCount}', label: l10n.createdShort),
              ],
            ),
            const SizedBox(height: 22),
            _MenuCard(
              items: [
                (l10n.history, Icons.history_rounded, () => context.push('/history')),
                (l10n.validateMissions, Icons.verified_outlined, () => context.push('/reviews')),
                (l10n.mentor, Icons.workspace_premium_outlined, () => context.push('/mentor')),
                (l10n.preferences, Icons.tune_rounded, () => context.push('/settings')),
                (l10n.notifications, Icons.notifications_none_rounded, () => context.push('/notifications')),
                (l10n.changePhoto, Icons.photo_camera_outlined, () => _changePhoto(context, ref)),
              ],
            ),
            const SizedBox(height: 16),
            WhyNotButton(label: l10n.signOut, secondary: true, onPressed: () => ref.read(sessionProvider.notifier).logout()),
          ],
        ),
      ),
    );
  }

  Future<void> _changePhoto(BuildContext context, WidgetRef ref) async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70, maxWidth: 1200);
      if (file == null) return;
      final api = ref.read(apiProvider);
      final url = await api.uploadImage(file.path);
      final user = await api.updateProfile(avatarUrl: url);
      ref.read(sessionProvider.notifier).setUser(user);
    } on ApiException catch (error) {
      if (context.mounted) showAppMessage(context, error.message);
    } catch (_) {
      if (context.mounted) showAppMessage(context, AppLocalizations.of(context).galleryError);
    }
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});
  final List<(String, IconData, VoidCallback)> items;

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
          for (var index = 0; index < items.length; index++) ...[
            ListTile(
              leading: Icon(items[index].$2, color: AppColors.accent),
              title: Text(items[index].$1, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              onTap: items[index].$3,
            ),
            if (index != items.length - 1) const Divider(height: 1, color: AppColors.line),
          ],
        ],
      ),
    );
  }
}

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  List<HistoryItem> _items = [];
  bool _loading = true;
  bool _offline = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await ref.read(apiProvider).history();
      await ref.read(localCacheProvider).saveHistory(items);
      if (mounted) setState(() { _items = items; _loading = false; _offline = false; });
    } on ApiException catch (error) {
      final cached = await ref.read(localCacheProvider).readHistory();
      if (!mounted) return;
      setState(() {
        _items = cached;
        _loading = false;
        _offline = error.isNetwork && cached.isNotEmpty;
        _error = cached.isEmpty ? error.message : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).history)),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
          : _error != null
              ? ErrorPanel(message: _error!, onRetry: _load)
              : ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    OfflineBanner(visible: _offline),
                    if (_items.isEmpty) Text(AppLocalizations.of(context).historyEmpty, style: const TextStyle(color: AppColors.muted)),
                    for (final item in _items) ...[
                      SurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.label, style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            Text(item.missionTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            Text('${item.categoryName} · ${difficultyLabel(item.difficulty)} · ${formatWhen(item.completedAt)}', style: const TextStyle(color: AppColors.muted)),
                            const SizedBox(height: 8),
                            Text('+${formatInt(item.xpAwarded)} XP', style: const TextStyle(fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).preferences)),
      body: PreferencesForm(completeOnboarding: false, title: AppLocalizations.of(context).prefsFine),
    );
  }
}
