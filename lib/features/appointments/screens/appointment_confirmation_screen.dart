import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/models/appointment.dart';
import '../../../core/models/health_center.dart';
import '../../../core/providers/user_session_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/public/detail_row.dart';
import '../../../shared/widgets/public/primary_button.dart';
import '../../../shared/widgets/public/warning_card.dart';
import 'appointment_ticket_screen.dart';

class AppointmentConfirmationScreen extends ConsumerStatefulWidget {
  final HealthCenter center;
  final String service;
  final String date;
  final String time;
  final DateTime dateTime;

  const AppointmentConfirmationScreen({
    super.key,
    required this.center,
    required this.service,
    required this.date,
    required this.time,
    required this.dateTime,
  });

  @override
  ConsumerState<AppointmentConfirmationScreen> createState() =>
      _AppointmentConfirmationScreenState();
}

class _AppointmentConfirmationScreenState
    extends ConsumerState<AppointmentConfirmationScreen> {
  final _reasonController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final user = ref.read(userSessionProvider);
    if (user == null) {
      setState(() => _error = 'Sesión no iniciada. Vuelve a ingresar.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final id = const Uuid().v4();
      final code = 'SUS-${id.substring(0, 8).toUpperCase()}';
      final reason = _reasonController.text.trim().isEmpty
          ? 'Consulta general'
          : _reasonController.text.trim();

      await FirebaseFirestore.instance.collection('appointments').doc(id).set({
        'appointmentId': id,
        'patientId': user.uid,
        'patientName': user.fullName,
        'healthCenterId': widget.center.id,
        'centerName': widget.center.name,
        'centerPhone': widget.center.phone,
        'address': widget.center.address,
        'serviceId': widget.service,
        'serviceName': widget.service,
        'date': Timestamp.fromDate(widget.dateTime),
        'time': widget.time,
        'status': 'confirmed',
        'priority': 'medium',
        'symptomSummary': reason,
        'generatedByAI': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      final appointment = Appointment(
        id: id,
        code: code,
        patientName: user.fullName,
        patientCi: user.ci,
        service: widget.service,
        reason: reason,
        date: widget.date,
        time: widget.time,
        centerName: widget.center.name,
        centerPhone: widget.center.phone,
        address: widget.center.address,
        status: AppointmentStatus.confirmed,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AppointmentTicketScreen(appointment: appointment),
        ),
      );
    } catch (e) {
      setState(() => _error = 'Error al guardar la cita: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userSessionProvider);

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
          'Confirmar cita',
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
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF005A9C), Color(0xFF0284C7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.bluePrimary.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.calendar_month,
                            color: Colors.white70, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Nueva cita médica',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.service,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      widget.center.name,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today,
                              color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            widget.date,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Icon(Icons.access_time,
                              color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            widget.time,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (user != null) ...[
                const Text(
                  'Datos del paciente',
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
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      DetailRow(
                          icon: Icons.person,
                          label: 'Nombre',
                          value: user.fullName),
                      const DetailDivider(),
                      DetailRow(
                          icon: Icons.badge, label: 'CI', value: user.ci),
                      const DetailDivider(),
                      DetailRow(
                          icon: Icons.location_on,
                          label: 'Centro',
                          value: widget.center.name),
                      const DetailDivider(),
                      DetailRow(
                          icon: Icons.place,
                          label: 'Dirección',
                          value: widget.center.address.isNotEmpty
                              ? widget.center.address
                              : widget.center.zone),
                      const DetailDivider(),
                      DetailRow(
                          icon: Icons.phone,
                          label: 'Teléfono',
                          value: widget.center.phone),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              const Text(
                'Motivo de consulta (opcional)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(14),
                  border:
                      Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                ),
                child: TextField(
                  controller: _reasonController,
                  maxLines: 3,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Ej. Control de presión arterial...',
                    hintStyle: TextStyle(
                      fontSize: 15,
                      color: AppColors.borderVisible,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              if (_error != null) ...[
                WarningCard.red(message: _error!, icon: Icons.error_outline),
                const SizedBox(height: 12),
              ],

              const WarningCard(
                message:
                    'Al confirmar, acepta llegar 10 minutos antes de su cita. En caso de cancelación, hágalo con al menos 2 horas de anticipación.',
                icon: Icons.info_outline,
              ),
              const SizedBox(height: 24),

              PrimaryButton(
                label: 'Confirmar cita',
                icon: Icons.check_circle,
                onTap: _confirm,
                loading: _loading,
                height: 56,
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                label: 'Modificar horario',
                icon: Icons.edit_calendar,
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
