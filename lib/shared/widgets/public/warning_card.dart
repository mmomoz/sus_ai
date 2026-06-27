import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class WarningCard extends StatelessWidget {
  final String message;
  final Color color;
  final Color borderColor;
  final IconData icon;
  final Widget? action;

  const WarningCard({
    super.key,
    required this.message,
    this.color = AppColors.orangeLight,
    this.borderColor = AppColors.orangeAlert,
    this.icon = Icons.warning_amber_rounded,
    this.action,
  });

  const WarningCard.red({
    super.key,
    required this.message,
    this.color = AppColors.redLight,
    this.borderColor = AppColors.redEmergency,
    this.icon = Icons.emergency,
    this.action,
  });

  const WarningCard.info({
    super.key,
    required this.message,
    this.color = const Color(0xFFEFF6FF),
    this.borderColor = const Color(0xFFBFDBFE),
    this.icon = Icons.info_outline,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: borderColor, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          if (action != null) ...[
            const SizedBox(height: 12),
            action!,
          ],
        ],
      ),
    );
  }
}
