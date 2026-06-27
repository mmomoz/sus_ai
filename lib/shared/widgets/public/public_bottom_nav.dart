import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum PublicTab { home, appointments, centers, profile }

class PublicBottomNav extends StatelessWidget {
  final PublicTab currentTab;
  final ValueChanged<PublicTab> onTabChanged;

  const PublicBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          )
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                label: 'Inicio',
                active: currentTab == PublicTab.home,
                onTap: () => onTabChanged(PublicTab.home),
              ),
              _NavItem(
                icon: Icons.calendar_month_outlined,
                activeIcon: Icons.calendar_month,
                label: 'Citas',
                active: currentTab == PublicTab.appointments,
                onTap: () => onTabChanged(PublicTab.appointments),
              ),
              _NavItem(
                icon: Icons.local_hospital_outlined,
                activeIcon: Icons.local_hospital,
                label: 'Centros',
                active: currentTab == PublicTab.centers,
                onTap: () => onTabChanged(PublicTab.centers),
              ),
              _NavItem(
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: 'Perfil',
                active: currentTab == PublicTab.profile,
                onTap: () => onTabChanged(PublicTab.profile),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.bluePrimary.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active ? activeIcon : icon,
              color: active ? AppColors.bluePrimary : AppColors.borderVisible,
              size: 24,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                color: active ? AppColors.bluePrimary : AppColors.borderVisible,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
