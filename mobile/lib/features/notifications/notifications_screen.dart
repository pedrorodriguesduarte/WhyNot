import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:why_not/core/network/api_exception.dart';
import 'package:why_not/core/theme/app_colors.dart';
import 'package:why_not/core/utils/labels.dart';
import 'package:why_not/features/session/session_controller.dart';
import 'package:why_not/shared/models/models.dart';
import 'package:why_not/shared/widgets/common.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  List<NotificationModel> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await ref.read(apiProvider).notifications();
      if (mounted) setState(() { _items = items; _loading = false; });
    } on ApiException catch (error) {
      if (mounted) setState(() { _error = error.message; _loading = false; });
    }
  }

  Future<void> _open(NotificationModel item) async {
    if (item.unread) {
      try {
        await ref.read(apiProvider).markNotificationRead(item.id);
        if (mounted) {
          setState(() {
            _items = [for (final current in _items) if (current.id == item.id) NotificationModel(id: current.id, title: current.title, body: current.body, type: current.type, createdAt: current.createdAt, readAt: DateTime.now()) else current];
          });
        }
      } on ApiException catch (error) {
        if (mounted) showAppMessage(context, error.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).notifications)),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
          : _error != null
              ? ErrorPanel(message: _error!, onRetry: _load)
              : ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: _items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    return SurfaceCard(
                      onTap: () => _open(item),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: TextStyle(fontWeight: FontWeight.w800, color: item.unread ? AppColors.accent : AppColors.white)),
                          const SizedBox(height: 6),
                          Text(item.body, style: const TextStyle(height: 1.35)),
                          const SizedBox(height: 8),
                          Text(formatWhen(item.createdAt), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
