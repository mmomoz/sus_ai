import 'package:flutter/material.dart';
import '../../../core/models/health_center.dart';
import '../../../core/models/service_type.dart';
import '../../../core/theme/app_colors.dart';
import 'appointment_calendar_screen.dart';

// Local icon map — icons are a UI concern, not business data
const _serviceIcons = <String, IconData>{
  'Medicina General': Icons.medical_services,
  'Odontología': Icons.sentiment_satisfied,
  'Enfermería': Icons.healing,
  'Vacunas': Icons.vaccines,
  'Control prenatal': Icons.pregnant_woman,
  'Pediatría': Icons.child_care,
  'Adulto mayor': Icons.elderly,
  'Laboratorio': Icons.biotech,
  'Farmacia': Icons.local_pharmacy,
  'Emergencia': Icons.emergency,
  'Medicina Interna': Icons.monitor_heart,
  'Cirugía': Icons.medical_information,
  'Traumatología': Icons.accessibility_new,
  'UCI': Icons.local_hospital,
  'Radiología': Icons.radio,
  'Ginecología': Icons.female,
  'Cardiología': Icons.favorite,
  'Neurología': Icons.psychology,
  'Dermatología': Icons.face,
};

ServiceType _toServiceType(String name) => ServiceType(
      id: name.replaceAll(' ', '_').toLowerCase(),
      name: name,
      icon: _serviceIcons[name] ?? Icons.more_horiz,
      description: _serviceDescription(name),
    );

String _serviceDescription(String name) => switch (name) {
      'Medicina General' => 'Consulta médica general',
      'Odontología' => 'Atención dental',
      'Enfermería' => 'Curación y control',
      'Vacunas' => 'Esquema de vacunación',
      'Control prenatal' => 'Seguimiento del embarazo',
      'Pediatría' => 'Atención infantil',
      'Adulto mayor' => 'Control del adulto mayor',
      'Laboratorio' => 'Análisis clínicos',
      'Farmacia' => 'Medicamentos SUS',
      'Emergencia' => 'Atención de emergencias',
      _ => 'Atención médica especializada',
    };

class ServiceSelectionScreen extends StatefulWidget {
  final HealthCenter center;

  const ServiceSelectionScreen({super.key, required this.center});

  @override
  State<ServiceSelectionScreen> createState() => _ServiceSelectionScreenState();
}

class _ServiceSelectionScreenState extends State<ServiceSelectionScreen> {
  String? _selectedService;

  List<ServiceType> get _availableServices =>
      widget.center.services.map(_toServiceType).toList();

  void _proceed() {
    if (_selectedService == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AppointmentCalendarScreen(
          center: widget.center,
          service: _selectedService!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final available = _availableServices;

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
          'Seleccionar servicio',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: AppColors.bluePrimary.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.bluePrimary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.local_hospital,
                              color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.center.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${widget.center.zone} · ${widget.center.distanceKm.toStringAsFixed(1)} km',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${widget.center.rating.toStringAsFixed(1)}★',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.yellowVoice,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    '¿Qué servicio necesitas?',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${available.length} servicios disponibles en este centro',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            Expanded(
              child: available.isEmpty
                  ? const Center(
                      child: Text(
                        'Este centro no tiene servicios registrados',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 4),
                      itemCount: available.length,
                      separatorBuilder: (_, i) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final svc = available[i];
                        final selected = _selectedService == svc.name;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedService = svc.name),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFFEFF6FF)
                                  : AppColors.cardWhite,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selected
                                    ? AppColors.bluePrimary
                                    : const Color(0xFFE2E8F0),
                                width: selected ? 2 : 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                )
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.bluePrimary
                                        : AppColors.backgroundSecondary,
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: Icon(
                                    svc.icon,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        svc.name,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? AppColors.bluePrimary
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        svc.description,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (selected)
                                  const Icon(Icons.check_circle,
                                      color: AppColors.bluePrimary, size: 22),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: GestureDetector(
                onTap: _selectedService != null ? _proceed : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    color: _selectedService != null
                        ? AppColors.bluePrimary
                        : AppColors.borderVisible.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: _selectedService != null
                        ? [
                            BoxShadow(
                              color:
                                  AppColors.bluePrimary.withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            )
                          ]
                        : [],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calendar_month, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Seleccionar horario',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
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
      ),
    );
  }
}
