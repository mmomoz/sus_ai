import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AccessibleTimeOptionCard extends StatelessWidget {
  final String dayLabel;
  final String time;
  final bool selected;
  final VoidCallback onTap;

  const AccessibleTimeOptionCard({
    super.key,
    required this.dayLabel,
    required this.time,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: selected ? AppColors.bluePrimary : AppColors.cardWhite,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppColors.bluePrimary : const Color(0xFFE2E8F0),
            width: selected ? 2.5 : 1.5,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.bluePrimary.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ],
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              color: selected ? Colors.white : AppColors.bluePrimary,
              size: 32,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dayLabel,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: selected ? Colors.white : AppColors.bluePrimary,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: Colors.white, size: 30),
          ],
        ),
      ),
    );
  }
}
