import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/health_center.dart';
import '../../../core/providers/centers_provider.dart';
import '../../../core/services/tts_service.dart';
import '../../../shared/widgets/accessibility/accessible_header.dart';
import 'caregiver_screen.dart';

class AccessibleEmergencyScreen extends ConsumerStatefulWidget {
  const AccessibleEmergencyScreen({super.key});

  @override
  ConsumerState<AccessibleEmergencyScreen> createState() =>
      _AccessibleEmergencyScreenState();
}

class _AccessibleEmergencyScreenState
    extends ConsumerState<AccessibleEmergencyScreen> {
  final _tts = TtsService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tts.speak(
        'Si tiene una emergencia médica, llame al ciento sesenta y ocho o acuda al hospital más cercano.',
        context: context,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final centersAsync = ref.watch(emergencyCentersProvider);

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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Emergencia\nmédica',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                        color: AppColors.redEmergency,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 20),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: AppColors.redLight,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.redEmergency, width: 2.5),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.warning, color: AppColors.redEmergency, size: 32),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Si se siente muy mal, llame al 168.',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    Semantics(
                      button: true,
                      label: 'Llamar al 168',
                      child: GestureDetector(
                        onTap: () => _tts.speak(
                          'Llamando al 168. Servicio de emergencias médicas.',
                          context: context,
                        ),
                        child: Container(
                          width: double.infinity,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.redEmergency,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.redEmergency.withValues(alpha: 0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              )
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.call, color: Colors.white, size: 32),
                              ),
                              const SizedBox(width: 16),
                              const Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Llamar 168',
                                    style: TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    'Emergencias médicas',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    _btn(
                      label: 'Llamar a mi familiar',
                      icon: Icons.people,
                      color: AppColors.greenConfirm,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CaregiverScreen()),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _btn(
                      label: 'Compartir ubicación',
                      icon: Icons.location_on,
                      color: AppColors.bluePrimary,
                      onTap: () => _tts.speak(
                        'Compartiendo su ubicación con servicios de emergencia.',
                        context: context,
                      ),
                    ),
                    const SizedBox(height: 24),

                    const Text(
                      'Hospital más cercano',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),

                    centersAsync.when(
                      loading: () => const Center(
                        child: CircularProgressIndicator(color: AppColors.redEmergency),
                      ),
                      error: (err, st) => Text(
                        'Error al cargar hospitales: $err',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      data: (centers) => centers.isEmpty
                          ? const Text(
                              'No hay hospitales de emergencia registrados.',
                              style: TextStyle(color: AppColors.textSecondary),
                            )
                          : _hospitalCard(centers.first),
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

  Widget _hospitalCard(HealthCenter h) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_hospital, color: AppColors.redEmergency, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  h.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                '${h.distanceKm.toStringAsFixed(1)} km',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.bluePrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            h.service,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            h.schedule,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () {},
            child: Container(
              width: double.infinity,
              height: 58,
              decoration: BoxDecoration(
                color: AppColors.bluePrimary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.directions, color: Colors.white, size: 24),
                  SizedBox(width: 10),
                  Text(
                    'Cómo llegar',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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
        height: 80,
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
            Icon(icon, color: Colors.white, size: 28),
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
