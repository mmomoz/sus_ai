import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/agent_recommendation.dart';
import '../../../core/providers/user_session_provider.dart';
import '../../../core/services/tts_service.dart';
import '../../../shared/widgets/accessibility/accessible_header.dart';
import '../../../shared/widgets/accessibility/accessible_step_indicator.dart';
import '../../../shared/widgets/accessibility/accessible_audio_button.dart';
import 'accessible_ticket_screen.dart';

class AccessibleConfirmationScreen extends ConsumerStatefulWidget {
  final AgentRecommendation recommendation;
  final String selectedDate;
  final String selectedTime;

  const AccessibleConfirmationScreen({
    super.key,
    required this.recommendation,
    required this.selectedDate,
    required this.selectedTime,
  });

  @override
  ConsumerState<AccessibleConfirmationScreen> createState() =>
      _AccessibleConfirmationScreenState();
}

class _AccessibleConfirmationScreenState
    extends ConsumerState<AccessibleConfirmationScreen> {
  final _tts = TtsService();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(userSessionProvider);
      final name = user?.fullName ?? 'Estimado paciente';
      _tts.speak(
        '$name, su cita será para ${widget.recommendation.service}, '
        '${widget.selectedDate} a las ${widget.selectedTime}, '
        'en ${widget.recommendation.center.name}. ¿Desea confirmar?',
        context: context,
      );
    });
  }

  Future<void> _confirm() async {
    setState(() => _loading = true);
    try {
      final user = ref.read(userSessionProvider);
      final patientName = user?.fullName ?? 'Paciente SUS';
      final patientId = user?.uid ?? '';
      final rec = widget.recommendation;

      final id = const Uuid().v4();
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(id)
          .set({
        'appointmentId': id,
        'patientId': patientId,
        'patientName': patientName,
        'healthCenterId': rec.center.id,
        'centerName': rec.center.name,
        'centerPhone': rec.center.phone,
        'address': rec.center.address,
        'serviceId': rec.service,
        'serviceName': rec.service,
        'symptomSummary': rec.reason,
        'date': Timestamp.fromDate(DateTime.now().add(const Duration(days: 1))),
        'time': widget.selectedTime,
        'status': 'confirmed',
        'isEmergency': rec.isEmergency,
        'channel': 'accessible',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      final confirmed = rec.toAppointment(patientName).copyWith(
        date: widget.selectedDate,
        time: widget.selectedTime,
        id: id,
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AccessibleTicketScreen(appointment: confirmed),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al confirmar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rec = widget.recommendation;
    final user = ref.watch(userSessionProvider);
    final patientName = user?.fullName ?? 'Paciente SUS';

    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      body: SafeArea(
        child: Column(
          children: [
            const AccessibleHeader(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AccessibleStepIndicator(total: 5, current: 4),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Confirme su cita',
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(26),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFFE2E8F0), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.07),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Column(
                        children: [
                          _row(Icons.person, 'Paciente', patientName),
                          const _Divider(),
                          _row(Icons.medical_services, 'Atención', rec.service),
                          const _Divider(),
                          _row(Icons.assignment, 'Motivo', rec.reason),
                          const _Divider(),
                          _row(Icons.location_on, 'Lugar', rec.center.name),
                          const _Divider(),
                          _row(Icons.calendar_today, 'Fecha', widget.selectedDate),
                          const _Divider(),
                          _rowLarge(Icons.access_time, 'Hora', widget.selectedTime),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    AccessibleAudioButton(
                      label: 'Escuchar de nuevo',
                      onTap: () => _tts.speak(
                        '$patientName, su cita será para ${rec.service}, '
                        '${widget.selectedDate} a las ${widget.selectedTime}, '
                        'en ${rec.center.name}. ¿Desea confirmar?',
                        context: context,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Semantics(
                      button: true,
                      label: 'Confirmar cita',
                      child: GestureDetector(
                        onTap: _loading ? null : _confirm,
                        child: Container(
                          width: double.infinity,
                          height: 92,
                          decoration: BoxDecoration(
                            color: AppColors.greenConfirm,
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.greenConfirm.withValues(alpha: 0.3),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              )
                            ],
                          ),
                          child: _loading
                              ? const Center(
                                  child: CircularProgressIndicator(color: Colors.white))
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.check_circle, color: Colors.white, size: 34),
                                    SizedBox(width: 14),
                                    Text(
                                      'Sí, confirmar',
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: double.infinity,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.bluePrimary, width: 2.5),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.edit, color: AppColors.bluePrimary, size: 26),
                            SizedBox(width: 12),
                            Text(
                              'No, cambiar',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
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

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.bluePrimary, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary)),
                Text(value,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowLarge(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.bluePrimary, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary)),
                Text(value,
                    style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9));
}
