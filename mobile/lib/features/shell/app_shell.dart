import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:why_not/core/theme/app_colors.dart';
import 'package:why_not/core/utils/labels.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: shell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xF00A0A0A),
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 70,
            child: Row(
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: l10n.navHome,
                  selected: shell.currentIndex == 0,
                  onTap: () => shell.goBranch(0),
                ),
                _NavItem(
                  icon: Icons.search_rounded,
                  label: l10n.navExplore,
                  selected: shell.currentIndex == 1,
                  onTap: () => shell.goBranch(1),
                ),
                Expanded(
                  child: Center(
                    child: GestureDetector(
                      onTap: () => shell.goBranch(2),
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: AppColors.accent.withValues(alpha: 0.38), blurRadius: 18, spreadRadius: 1),
                          ],
                        ),
                        child: const Icon(Icons.add_rounded, color: AppColors.background, size: 28),
                      ),
                    ),
                  ),
                ),
                _NavItem(
                  icon: Icons.emoji_events_outlined,
                  label: l10n.navWins,
                  selected: shell.currentIndex == 3,
                  onTap: () => shell.goBranch(3),
                ),
                _NavItem(
                  icon: Icons.person_outline_rounded,
                  label: l10n.navYou,
                  selected: shell.currentIndex == 4,
                  onTap: () => shell.goBranch(4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accent : AppColors.muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected)
              Container(
                width: 4,
                height: 4,
                margin: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: 0.8), blurRadius: 8)],
                ),
              )
            else
              const SizedBox(height: 8),
            Icon(icon, color: color, size: 23),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  height: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
