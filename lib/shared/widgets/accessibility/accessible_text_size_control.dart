import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum TextSizeLevel { normal, large, extraLarge }

class AccessibleTextSizeControl extends StatelessWidget {
  final TextSizeLevel current;
  final ValueChanged<TextSizeLevel> onChanged;

  const AccessibleTextSizeControl({
    super.key,
    required this.current,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
      ),
      child: Row(
        children: [
          _SizeOption(
            label: 'A',
            fontSize: 18,
            selected: current == TextSizeLevel.normal,
            onTap: () => onChanged(TextSizeLevel.normal),
            isFirst: true,
          ),
          Container(width: 1, height: 48, color: const Color(0xFFE2E8F0)),
          Expanded(
            child: Center(
              child: Text(
                'Tamaño de texto',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          Container(width: 1, height: 48, color: const Color(0xFFE2E8F0)),
          _SizeOption(
            label: 'AA',
            fontSize: 22,
            selected: current == TextSizeLevel.extraLarge,
            onTap: () => onChanged(TextSizeLevel.extraLarge),
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _SizeOption extends StatelessWidget {
  final String label;
  final double fontSize;
  final bool selected;
  final VoidCallback onTap;
  final bool isFirst;
  final bool isLast;

  const _SizeOption({
    required this.label,
    required this.fontSize,
    required this.selected,
    required this.onTap,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 52,
        decoration: BoxDecoration(
          color: selected ? AppColors.bluePrimary.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.horizontal(
            left: isFirst ? const Radius.circular(15) : Radius.zero,
            right: isLast ? const Radius.circular(15) : Radius.zero,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: selected ? AppColors.bluePrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
