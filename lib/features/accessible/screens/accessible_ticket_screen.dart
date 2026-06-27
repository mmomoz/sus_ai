import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/appointment.dart';
import '../../../core/services/tts_service.dart';
import '../../../shared/widgets/accessibility/accessible_header.dart';
import '../../../shared/widgets/accessibility/accessible_ticket_card.dart';
import 'caregiver_screen.dart';
import 'accessible_my_appointments_screen.dart';

class AccessibleTicketScreen extends StatefulWidget {
  final Appointment appointment;
  const AccessibleTicketScreen({super.key, required this.appointment});

  @override
  State<AccessibleTicketScreen> createState() => _AccessibleTicketScreenState();
}

class _AccessibleTicketScreenState extends State<AccessibleTicketScreen> {
  final _tts = TtsService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tts.speak(
        'Su cita fue confirmada. Lo esperamos ${widget.appointment.date} '
        'a las ${widget.appointment.time} en ${widget.appointment.centerName}. '
        'Lleve su carnet de identidad.',
        context: context,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final apt = widget.appointment;
    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      body: SafeArea(
        child: Column(
          children: [
            const AccessibleHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  children: [
                    AccessibleTicketCard(
                      date: apt.date,
                      time: apt.time,
                      centerName: apt.centerName,
                      service: apt.service,
                      code: apt.code,
                    ),
                    const SizedBox(height: 20),

                    Semantics(
                      button: true,
                      label: 'Escuchar cita',
                      child: GestureDetector(
                        onTap: () => _tts.speak(
                          'Su cita es el ${apt.date} a las ${apt.time} '
                          'en ${apt.centerName} para ${apt.service}.',
                          context: context,
                        ),
                        child: Container(
                          width: double.infinity,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.yellowVoice,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.yellowVoice.withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              )
                            ],
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.volume_up, color: AppColors.textPrimary, size: 30),
                              SizedBox(width: 12),
                              Text(
                                'Escuchar cita',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Semantics(
                      button: true,
                      label: 'Enviar a mi familiar',
                      child: GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CaregiverScreen(appointmentToSend: apt),
                          ),
                        ),
                        child: Container(
                          width: double.infinity,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.greenConfirm,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.greenConfirm.withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              )
                            ],
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.people, color: Colors.white, size: 30),
                              SizedBox(width: 12),
                              Text(
                                'Enviar a mi familiar',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        width: double.infinity,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.bluePrimary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.directions, color: Colors.white, size: 28),
                            SizedBox(width: 12),
                            Text(
                              'Cómo llegar',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        width: double.infinity,
                        height: 68,
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.bluePrimary, width: 2),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.call, color: AppColors.bluePrimary, size: 26),
                            SizedBox(width: 12),
                            Text(
                              'Llamar al centro',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.bluePrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundSecondary,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.people, color: AppColors.bluePrimary, size: 24),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'También puede avisar a su familiar después de confirmar.',
                              style: TextStyle(
                                fontSize: 15,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AccessibleMyAppointmentsScreen(),
                        ),
                      ),
                      child: Container(
                        width: double.infinity,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.calendar_view_day, color: AppColors.bluePrimary, size: 24),
                            SizedBox(width: 10),
                            Text(
                              'Ver mis citas',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.bluePrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
