import 'package:flutter/material.dart';
import 'package:why_not/core/constants/api_constants.dart';
import 'package:why_not/core/theme/app_colors.dart';
import 'package:why_not/core/utils/labels.dart';
import 'package:why_not/shared/models/models.dart';

class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({super.key, required this.user, this.size = 40, this.onTap, this.showLevel = false});

  final UserModel user;
  final double size;
  final VoidCallback? onTap;
  final bool showLevel;

  @override
  Widget build(BuildContext context) {
    final photo = resolveMedia(user.avatarUrl);
    final letter = user.firstName.isEmpty ? 'W' : user.firstName[0].toUpperCase();
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size + (showLevel ? 8 : 0),
        height: size + (showLevel ? 6 : 0),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.accent, Color(0xFF7CFF6B)],
                ),
                boxShadow: [
                  BoxShadow(color: AppColors.accent.withValues(alpha: 0.28), blurRadius: 16, spreadRadius: -2),
                ],
              ),
              child: CircleAvatar(
                backgroundColor: AppColors.surfaceHigh,
                backgroundImage: photo == null ? null : NetworkImage(photo),
                child: photo == null
                    ? Text(letter, style: TextStyle(fontWeight: FontWeight.w800, fontSize: size * 0.36, color: AppColors.white))
                    : null,
              ),
            ),
            if (showLevel)
              Positioned(
                right: -6,
                bottom: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: AppColors.background, width: 2),
                  ),
                  child: Text(
                    '${user.level}',
                    style: const TextStyle(color: AppColors.background, fontSize: 10, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class WhyNotButton extends StatelessWidget {
  const WhyNotButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.secondary = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool secondary;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final child = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: secondary ? AppColors.white : AppColors.background,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label),
              if (icon != null) ...[
                const SizedBox(width: 8),
                Icon(icon, size: 18),
              ],
            ],
          );

    if (secondary) {
      return SizedBox(
        width: double.infinity,
        height: 54,
        child: OutlinedButton(
          onPressed: loading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.white,
            side: const BorderSide(color: AppColors.line),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
          child: child,
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.background,
          disabledBackgroundColor: AppColors.white.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
        child: child,
      ),
    );
  }
}

class XpBar extends StatelessWidget {
  const XpBar({super.key, required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : (current / total).clamp(0.0, 1.0);
    return SizedBox(
      height: 8,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF242424),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                gradient: const LinearGradient(
                  colors: [Color(0xFF9BE000), AppColors.accent],
                ),
                boxShadow: [
                  BoxShadow(color: AppColors.accent.withValues(alpha: 0.45), blurRadius: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(18)});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.line),
          ),
          child: child,
        ),
      ),
    );
  }
}

class ErrorPanel extends StatelessWidget {
  const ErrorPanel({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: AppColors.muted, size: 36),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, height: 1.4)),
            if (onRetry != null) ...[
              const SizedBox(height: 18),
              WhyNotButton(label: AppLocalizations.of(context).tryAgain, onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(
        AppLocalizations.of(context).offlineBanner,
        style: const TextStyle(color: AppColors.muted, fontSize: 13),
      ),
    );
  }
}

class MetaChip extends StatelessWidget {
  const MetaChip({super.key, required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: AppColors.muted),
          const SizedBox(width: 4),
        ],
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.muted)),
      ],
    );
  }
}

IconData categoryIcon(String key) {
  return switch (key) {
    'compass' => Icons.explore_outlined,
    'dumbbell' => Icons.fitness_center,
    'users' => Icons.groups_outlined,
    'spark' => Icons.auto_awesome_outlined,
    'utensils' => Icons.restaurant_outlined,
    'building' => Icons.location_city_outlined,
    'zap' => Icons.bolt_outlined,
    'camera' => Icons.photo_camera_outlined,
    'tree' => Icons.park_outlined,
    'flag' => Icons.flag_outlined,
    'medal' => Icons.emoji_events_outlined,
    'calendar' => Icons.calendar_month_outlined,
    'crown' => Icons.workspace_premium_outlined,
    'flame' => Icons.local_fire_department_outlined,
    'badge' => Icons.verified_outlined,
    'plus' => Icons.add_circle_outline,
    _ => Icons.shuffle,
  };
}

void showAppMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: AppColors.surfaceHigh,
      behavior: SnackBarBehavior.floating,
    ),
  );
}
