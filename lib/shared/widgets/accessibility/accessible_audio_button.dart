import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AccessibleAudioButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool small;

  const AccessibleAudioButton({
    super.key,
    required this.onTap,
    this.label = 'Escuchar',
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          height: small ? 60 : 76,
          decoration: BoxDecoration(
            color: AppColors.yellowVoice,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.yellowVoice.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              )
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.volume_up, color: AppColors.textPrimary, size: small ? 24 : 30),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: small ? 18 : 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
