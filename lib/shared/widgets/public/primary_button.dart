import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final Color textColor;
  final IconData? icon;
  final bool loading;
  final bool outlined;
  final double height;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = AppColors.bluePrimary,
    this.textColor = Colors.white,
    this.icon,
    this.loading = false,
    this.outlined = false,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: loading ? null : onTap,
        child: Container(
          width: double.infinity,
          height: height,
          decoration: BoxDecoration(
            color: outlined ? Colors.transparent : (onTap == null ? const Color(0xFFCBD5E1) : color),
            border: outlined ? Border.all(color: color, width: 2) : null,
            borderRadius: BorderRadius.circular(18),
            boxShadow: outlined || onTap == null
                ? null
                : [
                    BoxShadow(
                      color: color.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ],
          ),
          child: loading
              ? Center(
                  child: CircularProgressIndicator(
                    color: outlined ? color : Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: outlined ? color : textColor, size: 22),
                      const SizedBox(width: 10),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: outlined
                            ? color
                            : (onTap == null ? const Color(0xFF94A3B8) : textColor),
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
