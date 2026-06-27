import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AccessibleYesNoButtons extends StatelessWidget {
  final VoidCallback onYes;
  final VoidCallback onNo;
  final String yesLabel;
  final String noLabel;

  const AccessibleYesNoButtons({
    super.key,
    required this.onYes,
    required this.onNo,
    this.yesLabel = 'Sí',
    this.noLabel = 'No',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: yesLabel,
            child: GestureDetector(
              onTap: onYes,
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.greenConfirm,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.greenConfirm.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle, color: Colors.white, size: 28),
                    const SizedBox(width: 10),
                    Text(
                      yesLabel,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Semantics(
            button: true,
            label: noLabel,
            child: GestureDetector(
              onTap: onNo,
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.redEmergency, width: 2.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cancel_outlined, color: AppColors.redEmergency, size: 28),
                    const SizedBox(width: 10),
                    Text(
                      noLabel,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppColors.redEmergency,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
