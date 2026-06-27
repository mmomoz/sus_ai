import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/appointment.dart';
import '../../../core/providers/appointments_provider.dart';
import '../../../core/providers/user_session_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/public/appointment_card.dart';
import '../../../shared/widgets/public/section_title.dart';
import 'appointment_ticket_screen.dart';
import 'cancel_appointment_screen.dart';
import 'reschedule_appointment_screen.dart';

class MyAppointmentsScreen extends ConsumerWidget {
  const MyAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userSessionProvider);

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Inicia sesión para ver tus citas')),
      );
    }

    final appointmentsAsync =
        ref.watch(patientAppointmentsProvider(user.uid));

    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Mis citas',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: appointmentsAsync.when(
          loading: () =>
              const Center(child: CircularProgressIndicator(color: AppColors.bluePrimary)),
          error: (err, st) => Center(
            child: Text(
              'Error al cargar citas:\n$err',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          data: (models) {
            final upcoming = models
                .where((a) => a.isUpcoming)
                .map((m) => m.toAppointment())
                .toList();
            final past = models
                .where((a) => !a.isUpcoming)
                .map((m) => m.toAppointment())
                .toList();

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  SectionTitle(
                    title: 'Próximas citas',
                    action: '${upcoming.length} activas',
                  ),
                  const SizedBox(height: 12),
                  if (upcoming.isEmpty)
                    _EmptyState(
                      message: 'No tienes citas próximas',
                      icon: Icons.calendar_today,
                    )
                  else
                    ...upcoming.map(
                      (apt) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: AppointmentCard(
                          appointment: apt,
                          onViewTicket: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  AppointmentTicketScreen(appointment: apt),
                            ),
                          ),
                          onReschedule:
                              apt.status != AppointmentStatus.cancelled
                                  ? () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              RescheduleAppointmentScreen(
                                                  appointment: apt),
                                        ),
                                      )
                                  : null,
                          onCancel: apt.status != AppointmentStatus.cancelled
                              ? () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          CancelAppointmentScreen(
                                              appointment: apt),
                                    ),
                                  )
                              : null,
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  const SectionTitle(title: 'Historial'),
                  const SizedBox(height: 12),
                  if (past.isEmpty)
                    _EmptyState(
                      message: 'Sin historial de citas',
                      icon: Icons.history,
                    )
                  else
                    ...past.map(
                      (apt) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: AppointmentCard(appointment: apt, compact: true),
                      ),
                    ),
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;

  const _EmptyState({required this.message, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppColors.borderVisible),
          const SizedBox(height: 10),
          Text(
            message,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
