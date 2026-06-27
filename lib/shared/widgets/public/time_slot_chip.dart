import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class TimeSlotChip extends StatelessWidget {
  final String time;
  final bool selected;
  final bool available;
  final VoidCallback onTap;

  const TimeSlotChip({
    super.key,
    required this.time,
    required this.selected,
    required this.onTap,
    this.available = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: available ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: !available
              ? const Color(0xFFF1F5F9)
              : selected
                  ? AppColors.bluePrimary
                  : AppColors.cardWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: !available
                ? const Color(0xFFE2E8F0)
                : selected
                    ? AppColors.bluePrimary
                    : const Color(0xFFE2E8F0),
            width: selected ? 2 : 1.5,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.bluePrimary.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                ]
              : null,
        ),
        child: Text(
          time,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: !available
                ? const Color(0xFFCBD5E1)
                : selected
                    ? Colors.white
                    : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
