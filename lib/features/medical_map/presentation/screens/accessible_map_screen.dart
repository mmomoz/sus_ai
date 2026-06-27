import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/maps/maps_config.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/accessibility/accessible_header.dart';
import '../../domain/entities/gis_center_entity.dart';
import '../providers/medical_map_provider.dart';
import 'medical_map_screen.dart';

/// Simplified map view for elderly / accessible mode.
/// Shows a single large card with the nearest open center.
/// Hides the Google Map behind a "Ver mapa" button.
class AccessibleMapScreen extends ConsumerStatefulWidget {
  const AccessibleMapScreen({super.key});

  @override
  ConsumerState<AccessibleMapScreen> createState() =>
      _AccessibleMapScreenState();
}

class _AccessibleMapScreenState extends ConsumerState<AccessibleMapScreen> {
  final _tts = TtsService();
  bool _locationInitialized = false;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    await ref.read(userLocationProvider.notifier).fetch();
    if (mounted) setState(() => _locationInitialized = true);
  }

  @override
  Widget build(BuildContext context) {
    final nearestAsync = ref.watch(nearestCenterProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundWarm,
      body: SafeArea(
        child: Column(
          children: [
            const AccessibleHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Centro de salud\nmás cercano',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (!_locationInitialized)
                      const Center(
                        child: CircularProgressIndicator(
                            color: AppColors.bluePrimary),
                      )
                    else
                      nearestAsync.when(
                        loading: () => const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.bluePrimary),
                        ),
                        error: (err, st) => _ErrorCard(
                          onRetry: () => ref.invalidate(nearestCenterProvider),
                        ),
                        data: (center) {
                          if (center == null) return _NoResultCard();
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _tts.speak(
                              'El centro más cercano es ${center.name}, '
                              '${center.distanceKm != null ? LocationService().formatDistance(center.distanceKm!) : ''}'
                              ' en ${center.municipality}.',
                              context: context,
                            );
                          });
                          return _CenterCard(center: center);
                        },
                      ),
                    const SizedBox(height: 24),

                    // "Ver mapa completo" button
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const MedicalMapScreen()),
                      ),
                      child: Container(
                        width: double.infinity,
                        height: 70,
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: AppColors.bluePrimary, width: 2),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.map_outlined,
                                color: AppColors.bluePrimary, size: 26),
                            SizedBox(width: 12),
                            Text(
                              'Ver mapa de centros',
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

                    // Emergency button
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const MedicalMapScreen(emergencyMode: true),
                        ),
                      ),
                      child: Container(
                        width: double.infinity,
                        height: 70,
                        decoration: BoxDecoration(
                          color: AppColors.redEmergency,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.emergency,
                                color: Colors.white, size: 26),
                            SizedBox(width: 12),
                            Text(
                              'Ver hospitales de emergencia',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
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

// ── Center card ────────────────────────────────────────────────────────────────

class _CenterCard extends StatelessWidget {
  final GisCenterEntity center;

  const _CenterCard({required this.center});

  @override
  Widget build(BuildContext context) {
    final loc = LocationService();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.bluePrimary, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.bluePrimary.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.bluePrimary.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  center.name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  center.level,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.bluePrimary,
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Distance row
                if (center.distanceKm != null)
                  _BigInfoRow(
                    icon: Icons.near_me,
                    label: loc.formatDistance(center.distanceKm!),
                    sub: '${loc.drivingMinutes(center.distanceKm!)} min en auto · '
                        '${loc.walkingMinutes(center.distanceKm!)} min caminando',
                    iconColor: AppColors.greenConfirm,
                  ),
                const SizedBox(height: 14),

                // Address
                if (center.address.isNotEmpty)
                  _BigInfoRow(
                    icon: Icons.location_on,
                    label: center.address,
                    iconColor: AppColors.bluePrimary,
                  ),
                const SizedBox(height: 14),

                // Schedule
                _BigInfoRow(
                  icon: Icons.schedule,
                  label: center.schedule.isNotEmpty
                      ? center.schedule
                      : 'Lunes a Viernes · 08:00–16:00',
                  iconColor: AppColors.textSecondary,
                ),
                const SizedBox(height: 14),

                // Status
                _StatusRow(status: center.currentStatus),
                const SizedBox(height: 20),

                // Primary CTA
                GestureDetector(
                  onTap: () => _openMaps(center),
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
                          'IR A ESTE CENTRO',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Call button
                if (center.phone.isNotEmpty)
                  GestureDetector(
                    onTap: () => _call(center.phone),
                    child: Container(
                      width: double.infinity,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.greenConfirm,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.call, color: Colors.white, size: 24),
                          const SizedBox(width: 10),
                          Text(
                            'Llamar: ${center.phone}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                if (center.emergencyAvailable) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _call(MapsConfig.emergencyPhone),
                    child: Container(
                      width: double.infinity,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.redEmergency,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.emergency, color: Colors.white, size: 24),
                          SizedBox(width: 10),
                          Text(
                            'Emergencias — Llamar al 168',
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openMaps(GisCenterEntity c) async {
    final uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${c.latitude},${c.longitude}');
    if (await canLaunchUrl(uri)) {
      launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }
}

class _BigInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? sub;
  final Color iconColor;

  const _BigInfoRow({
    required this.icon,
    required this.label,
    this.sub,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              if (sub != null)
                Text(
                  sub!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  final CenterStatus status;

  const _StatusRow({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    IconData icon;
    switch (status) {
      case CenterStatus.available:
        color = AppColors.greenConfirm;
        label = 'Disponible — puede atenderle ahora';
        icon = Icons.check_circle;
      case CenterStatus.limited:
        color = AppColors.yellowVoice;
        label = 'Cupos limitados — llame antes';
        icon = Icons.warning;
      case CenterStatus.full:
        color = AppColors.redEmergency;
        label = 'Sin cupos — pruebe otro centro';
        icon = Icons.cancel;
      case CenterStatus.closed:
        color = AppColors.textSecondary;
        label = 'Cerrado por el momento';
        icon = Icons.lock;
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorCard({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          const Icon(Icons.wifi_off, color: AppColors.textSecondary, size: 48),
          const SizedBox(height: 16),
          const Text(
            'Sin conexión a internet',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Verifique su conexión y vuelva a intentarlo.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.bluePrimary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Reintentar',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoResultCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: const Column(
        children: [
          Icon(Icons.local_hospital_outlined,
              color: AppColors.textSecondary, size: 48),
          SizedBox(height: 16),
          Text(
            'No se encontraron centros',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary),
          ),
          SizedBox(height: 8),
          Text(
            'Puede que no haya centros registrados\nen su área todavía.',
            textAlign: TextAlign.center,
            style:
                TextStyle(color: AppColors.textSecondary, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
