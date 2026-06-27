import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/appointment.dart';
import '../../../core/models/agent_recommendation.dart';
import '../../../core/models/health_center.dart';
import '../../../core/providers/appointments_provider.dart';
import '../../../core/providers/user_session_provider.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/accessibility/accessible_header.dart';
import '../../../shared/widgets/accessibility/accessible_audio_button.dart';
import 'caregiver_screen.dart';
import 'accessible_schedule_screen.dart';

class AccessibleMyAppointmentsScreen extends ConsumerStatefulWidget {
  const AccessibleMyAppointmentsScreen({super.key});

  @override
  ConsumerState<AccessibleMyAppointmentsScreen> createState() =>
      _AccessibleMyAppointmentsScreenState();
}

class _AccessibleMyAppointmentsScreenState
    extends ConsumerState<AccessibleMyAppointmentsScreen> {
  final _tts = TtsService();
  bool _showReschedule = false;
  bool _loading = false;

  Future<void> _cancel(String appointmentId) async {
    setState(() => _loading = true);
    try {
      if (appointmentId.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('appointments')
            .doc(appointmentId)
            .update({
          'status': 'cancelled',
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
    if (mounted) _tts.speak('Su cita fue cancelada.', context: context);
  }

  Future<void> _reschedule(
      String appointmentId, int daysOffset, String time) async {
    setState(() => _loading = true);
    try {
      final newDate = DateTime.now().add(Duration(days: daysOffset));
      if (appointmentId.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('appointments')
            .doc(appointmentId)
            .update({
          'date': Timestamp.fromDate(newDate),
          'time': time,
          'status': 'rescheduled',
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } finally {
      if (mounted) setState(() {_loading = false; _showReschedule = false;});
    }
    if (mounted) _tts.speak('Cita cambiada correctamente.', context: context);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userSessionProvider);

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Sin sesión activa')),
      );
    }

    final appointmentsAsync = ref.watch(patientAppointmentsProvider(user.uid));

    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      body: SafeArea(
        child: Column(
          children: [
            const AccessibleHeader(),
            Expanded(
              child: appointmentsAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.bluePrimary),
                ),
                error: (err, st) => Center(
                  child: Text(
                    'Error al cargar citas:\n$err',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                data: (models) {
                  final upcoming = models.where((m) => m.isUpcoming).toList();
                  final apt = upcoming.isNotEmpty
                      ? upcoming.first.toAppointment()
                      : null;

                  if (apt != null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!_loading) {
                        _tts.speak(
                          'Su próxima cita es ${apt.date} a las ${apt.time} '
                          'en ${apt.centerName} para ${apt.service}.',
                          context: context,
                        );
                      }
                    });
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Mi próxima cita',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (apt == null)
                          _emptyState()
                        else
                          _buildAppointmentCard(apt),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentCard(Appointment apt) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.bluePrimary, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.bluePrimary.withValues(alpha: 0.1),
                blurRadius: 14,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            children: [
              _aptRow(Icons.medical_services, apt.service, large: true),
              const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),
              _aptRow(Icons.calendar_today, apt.date),
              const SizedBox(height: 10),
              _aptRow(Icons.access_time, apt.time, extraLarge: true),
              const SizedBox(height: 10),
              _aptRow(Icons.location_on, apt.centerName),
            ],
          ),
        ),
        const SizedBox(height: 16),

        AccessibleAudioButton(
          label: 'Escuchar',
          onTap: () => _tts.speak(
            'Su cita es ${apt.date} a las ${apt.time} en ${apt.centerName} para ${apt.service}.',
            context: context,
          ),
        ),
        const SizedBox(height: 12),

        _btn(
          label: 'Enviar a familiar',
          icon: Icons.people,
          color: AppColors.greenConfirm,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CaregiverScreen(appointmentToSend: apt),
            ),
          ),
        ),
        const SizedBox(height: 12),

        if (!_showReschedule) ...[
          _btn(
            label: _loading ? 'Procesando...' : 'Cambiar cita',
            icon: Icons.edit_calendar,
            color: AppColors.bluePrimary,
            onTap: _loading ? () {} : () => setState(() => _showReschedule = true),
          ),
          const SizedBox(height: 12),
          _btn(
            label: _loading ? 'Cancelando...' : 'Cancelar cita',
            icon: Icons.cancel,
            color: AppColors.redEmergency,
            onTap: _loading ? () {} : () => _cancel(apt.id),
          ),
          const SizedBox(height: 12),
          _btn(
            label: 'Cómo llegar',
            icon: Icons.directions,
            color: AppColors.blueLight,
            onTap: () {},
          ),
        ] else ...[
          _buildRescheduleOptions(apt),
        ],
      ],
    );
  }

  Widget _buildRescheduleOptions(Appointment apt) {
    final options = [
      {'label': 'Mañana', 'time': '09:00', 'days': 1},
      {'label': 'En 3 días', 'time': '10:30', 'days': 3},
      {'label': 'La próxima semana', 'time': '09:00', 'days': 8},
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '¿Cuándo prefiere?',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        ...options.map((o) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: _loading
                    ? null
                    : () => _reschedule(apt.id, o['days'] as int, o['time'] as String),
                child: Container(
                  width: double.infinity,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.bluePrimary, width: 2),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            color: AppColors.bluePrimary, size: 28),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            o['label'] as String,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          o['time'] as String,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.bluePrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _goToVoiceSchedule(apt),
          child: Container(
            width: double.infinity,
            height: 68,
            decoration: BoxDecoration(
              color: AppColors.yellowVoice,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.mic, color: AppColors.textPrimary, size: 26),
                SizedBox(width: 10),
                Text(
                  'Hablar',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => setState(() => _showReschedule = false),
          child: const Center(
            child: Text(
              'Cancelar',
              style: TextStyle(
                fontSize: 18,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _goToVoiceSchedule(Appointment apt) {
    final center = HealthCenter(
      id: '',
      name: apt.centerName,
      type: 'Centro de salud',
      level: '',
      department: 'La Paz',
      municipality: 'La Paz',
      zone: '',
      distanceKm: 0,
      service: apt.service,
      services: [apt.service],
      schedule: '',
      phone: apt.centerPhone,
      address: apt.address,
      accessibility: const [],
      rating: 0,
      isOpen: true,
      hasEmergency: false,
      hasAccessibility: false,
      availableTimes: const [],
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AccessibleScheduleScreen(
          recommendation: AgentRecommendation(
            service: apt.service,
            reason: apt.reason,
            center: center,
            date: apt.date,
            time: apt.time,
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Column(
      children: [
        const SizedBox(height: 40),
        const Icon(Icons.calendar_today, color: AppColors.borderVisible, size: 80),
        const SizedBox(height: 20),
        const Text(
          'No tiene citas programadas',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _aptRow(IconData icon, String value,
      {bool large = false, bool extraLarge = false}) {
    return Row(
      children: [
        Icon(icon, color: AppColors.bluePrimary, size: 26),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: extraLarge ? 36 : large ? 26 : 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _btn({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 76,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 26),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
