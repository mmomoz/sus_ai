import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AccessibleStepIndicator extends StatelessWidget {
  final int total;
  final int current;

  const AccessibleStepIndicator({
    super.key,
    required this.total,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final active = i == current;
        final done = i < current;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 28 : 12,
          height: 12,
          decoration: BoxDecoration(
            color: done
                ? AppColors.greenConfirm
                : active
                    ? AppColors.bluePrimary
                    : const Color(0xFFCBD5E1),
            borderRadius: BorderRadius.circular(6),
          ),
        );
      }),
    );
  }
}
