import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/appointment.dart';
import '../../../shared/widgets/public/detail_row.dart';
import '../../../shared/widgets/public/primary_button.dart';

class CancelAppointmentScreen extends StatefulWidget {
  final Appointment appointment;

  const CancelAppointmentScreen({super.key, required this.appointment});

  @override
  State<CancelAppointmentScreen> createState() =>
      _CancelAppointmentScreenState();
}

class _CancelAppointmentScreenState extends State<CancelAppointmentScreen> {
  String? _selectedReason;
  bool _loading = false;

  static const List<String> _reasons = [
    'No puedo asistir',
    'Me siento mejor',
    'Voy a otro centro',
    'Problema personal',
    'Otra razón',
  ];

  Future<void> _cancel() async {
    if (_selectedReason == null) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    setState(() => _loading = false);

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Cita cancelada correctamente.'),
        backgroundColor: AppColors.greenConfirm,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Cancelar cita',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // Aviso
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.redLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: AppColors.redEmergency.withValues(alpha: 0.3),
                      width: 1.5),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        color: AppColors.redEmergency, size: 24),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Cancela con al menos 2 horas de anticipación para liberar el turno a otro paciente.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.redEmergency,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Resumen cita
              const Text(
                'Cita a cancelar',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                      color: const Color(0xFFE2E8F0), width: 1.5),
                ),
                child: Column(
                  children: [
                    DetailRow(
                      icon: Icons.medical_services,
                      label: 'Servicio',
                      value: widget.appointment.service,
                    ),
                    const DetailDivider(),
                    DetailRow(
                      icon: Icons.local_hospital,
                      label: 'Centro',
                      value: widget.appointment.centerName,
                    ),
                    const DetailDivider(),
                    DetailRow(
                      icon: Icons.calendar_today,
                      label: 'Fecha',
                      value: widget.appointment.date,
                    ),
                    const DetailDivider(),
                    DetailRow(
                      icon: Icons.access_time,
                      label: 'Hora',
                      value: widget.appointment.time,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Motivo
              const Text(
                'Motivo de cancelación',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ...List.generate(_reasons.length, (i) {
                final r = _reasons[i];
                final selected = _selectedReason == r;
                return GestureDetector(
                  onTap: () => setState(() => _selectedReason = r),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.redLight
                          : AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? AppColors.redEmergency
                            : const Color(0xFFE2E8F0),
                        width: selected ? 2 : 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          selected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: selected
                              ? AppColors.redEmergency
                              : AppColors.borderVisible,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          r,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected
                                ? AppColors.redEmergency
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 24),

              PrimaryButton(
                label: 'Cancelar cita',
                icon: Icons.cancel,
                onTap: _selectedReason != null ? _cancel : null,
                loading: _loading,
                color: AppColors.redEmergency,
                height: 56,
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                label: 'Mantener cita',
                icon: Icons.check,
                onTap: () => Navigator.pop(context),
                outlined: true,
                height: 48,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
