import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AccessibleTicketCard extends StatelessWidget {
  final String date;
  final String time;
  final String centerName;
  final String service;
  final String code;

  const AccessibleTicketCard({
    super.key,
    required this.date,
    required this.time,
    required this.centerName,
    required this.service,
    required this.code,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.greenConfirm, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.greenConfirm.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          // Header verde
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: const BoxDecoration(
              color: AppColors.greenConfirm,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            ),
            child: const Column(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 42),
                SizedBox(height: 6),
                Text(
                  'Cita confirmada',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          // Datos
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _ticketRow(Icons.calendar_today, date, large: true),
                const SizedBox(height: 12),
                _ticketRow(Icons.access_time, time, large: true),
                const SizedBox(height: 12),
                _ticketRow(Icons.location_on, centerName),
                const SizedBox(height: 12),
                _ticketRow(Icons.medical_services, service),
                const Divider(height: 28, thickness: 1),
                // QR mock
                Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    color: AppColors.backgroundSecondary,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
                  ),
                  child: const Center(
                    child: Icon(Icons.qr_code_2, size: 90, color: AppColors.textPrimary),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  code,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.yellowLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.yellowVoice, width: 1.5),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.badge, color: Color(0xFF92610A), size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Lleve su carnet de identidad',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF92610A),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ticketRow(IconData icon, String value, {bool large = false}) {
    return Row(
      children: [
        Icon(icon, color: AppColors.greenConfirm, size: 26),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: large ? 32 : 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
