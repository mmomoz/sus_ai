import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';

class FormFieldCard extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final IconData? prefixIcon;
  final Widget? suffix;
  final int maxLines;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;

  const FormFieldCard({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.readOnly = false,
    this.onTap,
    this.prefixIcon,
    this.suffix,
    this.maxLines = 1,
    this.initialValue,
    this.onChanged,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: readOnly ? onTap : null,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.cardWhite,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
            ),
            child: Row(
              children: [
                if (prefixIcon != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: Icon(prefixIcon, color: AppColors.bluePrimary, size: 20),
                  ),
                ],
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: keyboardType,
                    readOnly: readOnly,
                    maxLines: maxLines,
                    onChanged: onChanged,
                    inputFormatters: inputFormatters,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: const TextStyle(
                        fontSize: 15,
                        color: AppColors.borderVisible,
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: prefixIcon != null ? 10 : 14,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                if (suffix != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: suffix!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
