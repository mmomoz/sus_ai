import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AccessibleEmergencyCard extends StatelessWidget {
  final String message;
  final VoidCallback onCall168;

  const AccessibleEmergencyCard({
    super.key,
    required this.message,
    required this.onCall168,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.redLight,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.redEmergency, width: 2.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.emergency, color: AppColors.redEmergency, size: 32),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Emergencia médica',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.redEmergency,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          Semantics(
            button: true,
            label: 'Llamar al 168',
            child: GestureDetector(
              onTap: onCall168,
              child: Container(
                width: double.infinity,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.redEmergency,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.redEmergency.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.call, color: Colors.white, size: 30),
                    SizedBox(width: 12),
                    Text(
                      'Llamar 168',
                      style: TextStyle(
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
        ],
      ),
    );
  }
}
