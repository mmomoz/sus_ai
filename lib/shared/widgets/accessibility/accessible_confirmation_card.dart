import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ConfirmationRow {
  final IconData icon;
  final Color? iconColor;
  final String? label;
  final String value;
  final Color? valueColor;
  final bool valueLarge;

  const ConfirmationRow({
    required this.icon,
    required this.value,
    this.iconColor,
    this.label,
    this.valueColor,
    this.valueLarge = false,
  });
}

class AccessibleConfirmationCard extends StatelessWidget {
  final List<ConfirmationRow> rows;
  final Color? borderColor;

  const AccessibleConfirmationCard({
    super.key,
    required this.rows,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: borderColor ?? const Color(0xFFE2E8F0),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rows.map(_buildRow).toList(),
      ),
    );
  }

  Widget _buildRow(ConfirmationRow row) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(row.icon, color: row.iconColor ?? AppColors.bluePrimary, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (row.label != null)
                  Text(
                    row.label!,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                Text(
                  row.value,
                  style: TextStyle(
                    fontSize: row.valueLarge ? 30 : 22,
                    fontWeight: FontWeight.w800,
                    color: row.valueColor ?? AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
