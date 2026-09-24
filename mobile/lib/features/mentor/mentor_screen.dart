import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:why_not/core/network/api_exception.dart';
import 'package:why_not/core/theme/app_colors.dart';
import 'package:why_not/features/session/session_controller.dart';
import 'package:why_not/shared/models/models.dart';
import 'package:why_not/core/utils/labels.dart';
import 'package:why_not/shared/widgets/common.dart';

class MentorScreen extends ConsumerStatefulWidget {
  const MentorScreen({super.key});

  @override
  ConsumerState<MentorScreen> createState() => _MentorScreenState();
}

class _MentorScreenState extends ConsumerState<MentorScreen> {
  Map<String, dynamic>? _status;
  AppConfigModel? _config;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = ref.read(apiProvider);
      final status = await api.mentorStatus();
      final config = await api.config();
      if (!mounted) return;
      setState(() { _status = status; _config = config; _loading = false; });
    } on ApiException catch (error) {
      if (mounted) setState(() { _error = error.message; _loading = false; });
    }
  }

  Future<void> _buy() async {
    setState(() => _busy = true);
    try {
      final api = ref.read(apiProvider);
      final payment = await api.createPayment('MENTOR_PREMIUM');
      await api.confirmPayment(payment.id);
      final user = await api.me();
      ref.read(sessionProvider.notifier).setUser(user);
      if (!mounted) return;
      showAppMessage(context, AppLocalizations.of(context).mentorActive);
      await _load();
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    final config = _config;
    final active = status?['active'] == true;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.mentor)),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
          : _error != null
              ? ErrorPanel(message: _error!, onRetry: _load)
              : ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(active ? l10n.mentor.toUpperCase() : l10n.mentorNotYet, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(
                      active
                          ? l10n.mentorActiveHint(status!['type'] == 'PREMIUM' ? l10n.mentorPremiumType : l10n.mentorLotteryType)
                          : l10n.mentorInactiveHint(config!.mentorLotteryPercent),
                      style: const TextStyle(color: AppColors.muted, height: 1.4),
                    ),
                    const SizedBox(height: 24),
                    SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${status!['createdMissions'] ?? 0}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                          Text(l10n.missionsCreated, style: const TextStyle(color: AppColors.muted)),
                          const SizedBox(height: 12),
                          Text('${status['communityCompletions'] ?? 0}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                          Text(l10n.communityCompletions, style: const TextStyle(color: AppColors.muted)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (active)
                      WhyNotButton(label: l10n.createChallenge, onPressed: () => context.push('/mentor/challenge'))
                    else ...[
                      Text(config!.mentorPremiumPrice.label, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.accent)),
                      const SizedBox(height: 8),
                      Text(
                        config.paymentProvider == 'mock' ? l10n.buyMock : l10n.gatewayMissing,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 16),
                      WhyNotButton(label: l10n.becomeMentor(config.mentorPremiumPrice.label), loading: _busy, onPressed: _buy),
                    ],
                  ],
                ),
    );
  }
}
