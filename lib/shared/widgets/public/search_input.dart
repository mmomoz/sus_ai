import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class SearchInput extends StatelessWidget {
  final String hint;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final bool showMic;

  const SearchInput({
    super.key,
    this.hint = 'Buscar servicios, centros o especialidades',
    this.onTap,
    this.onChanged,
    this.readOnly = false,
    this.showMic = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: readOnly ? onTap : null,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 14),
            const Icon(Icons.search, color: AppColors.textSecondary, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: readOnly
                  ? Text(
                      hint,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.borderVisible,
                        fontWeight: FontWeight.w400,
                      ),
                    )
                  : TextField(
                      onChanged: onChanged,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: hint,
                        hintStyle: const TextStyle(
                          fontSize: 15,
                          color: AppColors.borderVisible,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
            ),
            if (showMic) ...[
              Container(
                width: 36,
                height: 36,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: AppColors.bluePrimary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.mic, color: Colors.white, size: 18),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
