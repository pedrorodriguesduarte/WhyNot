import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:why_not/core/constants/api_constants.dart';
import 'package:why_not/core/network/api_exception.dart';
import 'package:why_not/core/theme/app_colors.dart';
import 'package:why_not/core/utils/labels.dart';
import 'package:why_not/features/session/session_controller.dart';
import 'package:why_not/shared/widgets/common.dart';

class MentorReviewScreen extends ConsumerStatefulWidget {
  const MentorReviewScreen({super.key});

  @override
  ConsumerState<MentorReviewScreen> createState() => _MentorReviewScreenState();
}

class _MentorReviewScreenState extends ConsumerState<MentorReviewScreen> {
  List<Map<String, dynamic>> _items = [];
  int _done = 0;
  bool _loading = true;
  String? _error;
  String? _busyId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await ref.read(apiProvider).pendingReviews();
      if (!mounted) return;
      setState(() {
        _items = ((data['items'] as List?) ?? []).cast<Map<String, dynamic>>();
        _done = (data['doneToday'] as num?)?.toInt() ?? 0;
        _loading = false;
        _error = null;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() { _error = error.message; _loading = false; });
    }
  }

  Future<void> _decide(String id, String decision) async {
    setState(() => _busyId = id);
    try {
      await ref.read(apiProvider).reviewMission(id, decision);
      await _load();
    } on ApiException catch (error) {
      if (mounted) showAppMessage(context, error.message);
      await _load();
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.validateMissions)),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
          : _error != null
              ? ErrorPanel(message: _error!, onRetry: _load)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  children: [
                    Text(l10n.reviewsToday(_done), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.accent)),
                    const SizedBox(height: 6),
                    Text(l10n.mentorDuty, style: const TextStyle(color: AppColors.muted, height: 1.35)),
                    const SizedBox(height: 18),
                    if (_items.isEmpty)
                      Text(l10n.reviewEmpty, style: const TextStyle(color: AppColors.muted))
                    else
                      for (final item in _items) ...[
                        _ReviewCard(
                          item: item,
                          busy: _busyId == item['assignmentId'],
                          onApprove: () => _decide(item['assignmentId'] as String, 'APPROVED'),
                          onReject: () => _decide(item['assignmentId'] as String, 'REJECTED'),
                        ),
                        const SizedBox(height: 12),
                      ],
                  ],
                ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.item, required this.busy, required this.onApprove, required this.onReject});
  final Map<String, dynamic> item;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final photo = resolveMedia(item['photoUrl'] as String?);
    final video = item['videoUrl'] as String?;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item['playerName'] as String? ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text('@${item['username'] ?? ''}', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text(item['title'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(item['description'] as String? ?? '', style: const TextStyle(color: AppColors.muted, height: 1.35)),
          if ((item['note'] as String?)?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Text(item['note'] as String, style: const TextStyle(height: 1.35)),
          ],
          if (photo != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(photo, height: 180, width: double.infinity, fit: BoxFit.cover),
            ),
          ] else if (video != null) ...[
            const SizedBox(height: 12),
            const Icon(Icons.videocam_rounded, color: AppColors.accent),
            Text(l10n.proofVideo, style: const TextStyle(color: AppColors.muted)),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: WhyNotButton(label: l10n.rejectProof, secondary: true, loading: busy, onPressed: onReject)),
              const SizedBox(width: 10),
              Expanded(child: WhyNotButton(label: l10n.approveProof, loading: busy, onPressed: onApprove)),
            ],
          ),
        ],
      ),
    );
  }
}
