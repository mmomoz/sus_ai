import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../common/app_logo.dart';

class AccessibleHeader extends StatelessWidget {
  final bool showAccessibleBadge;
  final VoidCallback? onModeChange;

  const AccessibleHeader({
    super.key,
    this.showAccessibleBadge = true,
    this.onModeChange,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const AppLogo(size: 40),
          if (showAccessibleBadge)
            GestureDetector(
              onTap: onModeChange,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.yellowLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.yellowVoice, width: 1.5),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.accessibility_new, color: AppColors.yellowVoice, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Modo accesible',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92610A),
                      ),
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
