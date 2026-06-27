import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/maps/maps_config.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/gis_center_entity.dart';
import '../providers/medical_map_provider.dart';

/// Full-screen emergency overlay shown when [isEmergencyMode] is true.
/// Lists only hospitals with emergencyAvailable=true, sorted by distance.
/// Highlights the nearest one with a big "IR" button.
class EmergencyMapOverlay extends ConsumerWidget {
  final VoidCallback onClose;
  final void Function(GisCenterEntity) onNavigate;

  const EmergencyMapOverlay({
    super.key,
    required this.onClose,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final centersAsync = ref.watch(emergencyGisCentersProvider);
    final loc = LocationService();

    return Material(
      color: Colors.black.withValues(alpha: 0.85),
      child: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
              child: Row(
                children: [
                  const Icon(Icons.emergency, color: Colors.white, size: 28),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Modo Emergencia',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'Hospitales con urgencias más cercanos',
                          style: TextStyle(
                              color: Color(0xFFCBD5E1), fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: onClose,
                  ),
                ],
              ),
            ),

            // Emergency call button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: GestureDetector(
                onTap: () => _call(MapsConfig.emergencyPhone),
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.redEmergency,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.call, color: Colors.white, size: 26),
                      SizedBox(width: 12),
                      Text(
                        'Llamar al 168 — Emergencias',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Hospital list
            Expanded(
              child: centersAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                error: (err, st) => const Center(
                  child: Text(
                    'Error al cargar hospitales',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                data: (centers) {
                  if (centers.isEmpty) {
                    return const Center(
                      child: Text(
                        'No se encontraron hospitales de emergencia\nen su área.',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: centers.length,
                    itemBuilder: (context, i) {
                      final c = centers[i];
                      final isNearest = i == 0;
                      return _HospitalCard(
                        center: c,
                        isNearest: isNearest,
                        loc: loc,
                        onNavigate: () => onNavigate(c),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }
}

class _HospitalCard extends StatelessWidget {
  final GisCenterEntity center;
  final bool isNearest;
  final LocationService loc;
  final VoidCallback onNavigate;

  const _HospitalCard({
    required this.center,
    required this.isNearest,
    required this.loc,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isNearest
            ? AppColors.redEmergency.withValues(alpha: 0.15)
            : const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: isNearest
            ? Border.all(color: AppColors.redEmergency, width: 1.5)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (isNearest)
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.redEmergency,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'MÁS CERCANO',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              Expanded(
                child: Text(
                  center.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            center.address.isNotEmpty
                ? center.address
                : center.municipality,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              if (center.distanceKm != null) ...[
                const Icon(Icons.near_me, size: 14, color: Color(0xFF94A3B8)),
                const SizedBox(width: 4),
                Text(
                  loc.formatDistance(center.distanceKm!),
                  style: const TextStyle(
                      color: Color(0xFF94A3B8), fontSize: 13),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.drive_eta, size: 14, color: Color(0xFF94A3B8)),
                const SizedBox(width: 4),
                Text(
                  '${loc.drivingMinutes(center.distanceKm!)} min',
                  style: const TextStyle(
                      color: Color(0xFF94A3B8), fontSize: 13),
                ),
              ],
              const Spacer(),
              GestureDetector(
                onTap: onNavigate,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isNearest
                        ? AppColors.redEmergency
                        : const Color(0xFF334155),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.directions, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'IR',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
