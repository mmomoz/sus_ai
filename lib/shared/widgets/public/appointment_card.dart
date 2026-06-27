import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/appointment.dart';
import '../common/status_badge.dart';

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback? onViewTicket;
  final VoidCallback? onReschedule;
  final VoidCallback? onCancel;
  final VoidCallback? onDirections;
  final bool compact;

  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onViewTicket,
    this.onReschedule,
    this.onCancel,
    this.onDirections,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.medical_services, color: _iconColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appointment.service,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        appointment.centerName,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: _statusLabel,
                  backgroundColor: _badgeBg,
                  textColor: _badgeText,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: AppColors.bluePrimary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      appointment.date,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(Icons.access_time, size: 16, color: AppColors.bluePrimary),
                  const SizedBox(width: 6),
                  Text(
                    appointment.time,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.bluePrimary,
                    ),
                  ),
                ],
              ),
            ),
            if (!compact && appointment.status != AppointmentStatus.cancelled) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  if (onViewTicket != null)
                    Expanded(
                      child: _SmallBtn(
                        label: 'Ver ticket',
                        icon: Icons.confirmation_number,
                        color: AppColors.bluePrimary,
                        onTap: onViewTicket!,
                      ),
                    ),
                  if (onReschedule != null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SmallBtn(
                        label: 'Reprogramar',
                        icon: Icons.edit_calendar,
                        color: AppColors.blueLight,
                        onTap: onReschedule!,
                      ),
                    ),
                  ],
                  if (onCancel != null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SmallBtn(
                        label: 'Cancelar',
                        icon: Icons.cancel,
                        color: AppColors.redEmergency,
                        onTap: onCancel!,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String get _statusLabel {
    switch (appointment.status) {
      case AppointmentStatus.confirmed:
        return 'Confirmada';
      case AppointmentStatus.pending:
        return 'Pendiente';
      case AppointmentStatus.cancelled:
        return 'Cancelada';
      case AppointmentStatus.rescheduled:
        return 'Reprogramada';
    }
  }

  Color get _badgeBg {
    switch (appointment.status) {
      case AppointmentStatus.confirmed:
        return AppColors.greenLight;
      case AppointmentStatus.pending:
        return const Color(0xFFFFF8DC);
      case AppointmentStatus.cancelled:
        return AppColors.redLight;
      case AppointmentStatus.rescheduled:
        return const Color(0xFFEFF6FF);
    }
  }

  Color get _badgeText {
    switch (appointment.status) {
      case AppointmentStatus.confirmed:
        return AppColors.greenConfirm;
      case AppointmentStatus.pending:
        return const Color(0xFF92610A);
      case AppointmentStatus.cancelled:
        return AppColors.redEmergency;
      case AppointmentStatus.rescheduled:
        return AppColors.bluePrimary;
    }
  }

  Color get _borderColor {
    switch (appointment.status) {
      case AppointmentStatus.confirmed:
        return AppColors.greenConfirm;
      case AppointmentStatus.pending:
        return AppColors.yellowVoice;
      case AppointmentStatus.cancelled:
        return AppColors.redLight;
      case AppointmentStatus.rescheduled:
        return AppColors.bluePrimary;
    }
  }

  Color get _iconBg {
    switch (appointment.status) {
      case AppointmentStatus.confirmed:
        return AppColors.greenLight;
      case AppointmentStatus.pending:
        return const Color(0xFFFFF8DC);
      case AppointmentStatus.cancelled:
        return AppColors.redLight;
      case AppointmentStatus.rescheduled:
        return const Color(0xFFEFF6FF);
    }
  }

  Color get _iconColor {
    switch (appointment.status) {
      case AppointmentStatus.confirmed:
        return AppColors.greenConfirm;
      case AppointmentStatus.pending:
        return AppColors.yellowVoice;
      case AppointmentStatus.cancelled:
        return AppColors.redEmergency;
      case AppointmentStatus.rescheduled:
        return AppColors.bluePrimary;
    }
  }
}

class _SmallBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _SmallBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
