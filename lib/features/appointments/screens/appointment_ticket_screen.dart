import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/appointment.dart';
import '../../../shared/widgets/public/primary_button.dart';
import '../../public/screens/public_home_screen.dart';

class AppointmentTicketScreen extends StatelessWidget {
  final Appointment appointment;

  const AppointmentTicketScreen({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Tu ticket de cita',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.textPrimary),
            onPressed: () => Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const PublicHomeScreen()),
              (route) => false,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 12),

              // Éxito
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.greenLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle,
                        color: AppColors.greenConfirm, size: 24),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '¡Cita agendada con éxito! Guarda este ticket.',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.greenConfirm,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Ticket card
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.greenConfirm, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.greenConfirm.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    // Header verde
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: AppColors.greenConfirm,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(22),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.confirmation_number,
                              color: Colors.white, size: 36),
                          const SizedBox(height: 8),
                          const Text(
                            'TICKET DE CITA',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white70,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            appointment.code,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Línea punteada
                    Row(
                      children: List.generate(
                        30,
                        (i) => Expanded(
                          child: Container(
                            height: 1,
                            color: i.isEven
                                ? AppColors.greenConfirm.withValues(alpha: 0.4)
                                : Colors.transparent,
                          ),
                        ),
                      ),
                    ),

                    // Detalles
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _TicketRow(
                            label: 'Paciente',
                            value: appointment.patientName,
                            icon: Icons.person,
                          ),
                          const SizedBox(height: 10),
                          _TicketRow(
                            label: 'CI',
                            value: appointment.patientCi,
                            icon: Icons.badge,
                          ),
                          const SizedBox(height: 10),
                          _TicketRow(
                            label: 'Servicio',
                            value: appointment.service,
                            icon: Icons.medical_services,
                          ),
                          const SizedBox(height: 10),
                          _TicketRow(
                            label: 'Centro',
                            value: appointment.centerName,
                            icon: Icons.local_hospital,
                          ),
                          const SizedBox(height: 10),
                          _TicketRow(
                            label: 'Fecha',
                            value: appointment.date,
                            icon: Icons.calendar_today,
                          ),
                          const SizedBox(height: 10),
                          _TicketRow(
                            label: 'Hora',
                            value: appointment.time,
                            icon: Icons.access_time,
                          ),
                          if (appointment.reason.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            _TicketRow(
                              label: 'Motivo',
                              value: appointment.reason,
                              icon: Icons.notes,
                            ),
                          ],
                          const SizedBox(height: 16),

                          // QR mock
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: AppColors.backgroundSecondary,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: const Color(0xFFE2E8F0), width: 1.5),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.qr_code_2,
                                    size: 72, color: AppColors.textPrimary),
                                Text(
                                  'QR ticket',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Presenta este ticket al llegar al centro de salud',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Acciones
              Row(
                children: [
                  Expanded(
                    child: _ActionBtn(
                      label: 'Compartir',
                      icon: Icons.share,
                      color: AppColors.bluePrimary,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ActionBtn(
                      label: 'Guardar PDF',
                      icon: Icons.picture_as_pdf,
                      color: AppColors.blueLight,
                      onTap: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'Ir al inicio',
                icon: Icons.home,
                onTap: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const PublicHomeScreen()),
                  (route) => false,
                ),
                height: 52,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _TicketRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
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
        height: 48,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Re-export DetailRow/DetailDivider via import so ticket screen can show rows
// (already imported via detail_row.dart)
