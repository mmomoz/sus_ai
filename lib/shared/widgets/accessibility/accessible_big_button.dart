import 'package:flutter/material.dart';

class AccessibleBigButton extends StatelessWidget {
  final String label;
  final String? subtitle;
  final IconData icon;
  final Color backgroundColor;
  final Color textColor;
  final VoidCallback onTap;
  final double minHeight;
  final bool outlined;

  const AccessibleBigButton({
    super.key,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.textColor,
    required this.onTap,
    this.subtitle,
    this.minHeight = 88,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          constraints: BoxConstraints(minHeight: minHeight),
          width: double.infinity,
          decoration: BoxDecoration(
            color: outlined ? Colors.transparent : backgroundColor,
            border: outlined ? Border.all(color: backgroundColor, width: 2.5) : null,
            borderRadius: BorderRadius.circular(24),
            boxShadow: outlined
                ? null
                : [
                    BoxShadow(
                      color: backgroundColor.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: outlined
                        ? backgroundColor.withValues(alpha: 0.12)
                        : Colors.white.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: outlined ? backgroundColor : textColor, size: 30),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: outlined ? backgroundColor : textColor,
                          height: 1.1,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: outlined
                                ? backgroundColor.withValues(alpha: 0.8)
                                : textColor.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
