import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/maps/maps_config.dart';
import '../../../../core/providers/user_session_provider.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/gis_center_entity.dart';
import '../providers/medical_map_provider.dart';

class CenterBottomSheet extends ConsumerWidget {
  final GisCenterEntity center;
  final VoidCallback? onGetDirections;
  final VoidCallback? onBookAppointment;

  const CenterBottomSheet({
    super.key,
    required this.center,
    this.onGetDirections,
    this.onBookAppointment,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userSessionProvider);
    final favoritesAsync = user != null
        ? ref.watch(favoritesProvider(user.uid))
        : const AsyncValue<List<String>>.data([]);
    final isFavorite = favoritesAsync.valueOrNull?.contains(center.id) ?? false;
    final loc = LocationService();

    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    // Header
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _LevelBadge(level: center.level),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                center.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${center.municipality} · ${center.department}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? AppColors.redEmergency : AppColors.textSecondary,
                          ),
                          onPressed: user == null
                              ? null
                              : () async {
                                  final repo = ref.read(medicalMapRepositoryProvider);
                                  if (isFavorite) {
                                    await repo.removeFavorite(user.uid, center.id);
                                  } else {
                                    await repo.saveFavorite(user.uid, center.id);
                                  }
                                },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Status & distance row
                    Row(
                      children: [
                        _StatusChip(status: center.currentStatus),
                        const SizedBox(width: 8),
                        if (center.distanceKm != null) ...[
                          const Icon(Icons.directions_walk,
                              size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            loc.formatDistance(center.distanceKm!),
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.access_time,
                              size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            '${loc.drivingMinutes(center.distanceKm!)} min en auto',
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.textSecondary),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Info rows
                    if (center.address.isNotEmpty)
                      _InfoRow(
                          icon: Icons.location_on,
                          text: center.address),
                    if (center.phone.isNotEmpty)
                      _InfoRow(
                          icon: Icons.phone,
                          text: center.phone,
                          onTap: () => _call(center.phone)),
                    _InfoRow(
                        icon: Icons.schedule,
                        text: center.schedule.isNotEmpty
                            ? center.schedule
                            : _formatHours(center.openingHours)),
                    if (center.emergencyAvailable)
                      const _InfoRow(
                          icon: Icons.emergency,
                          text: 'Servicio de emergencias 24h',
                          iconColor: AppColors.redEmergency),
                    if (center.hasWheelchairAccess)
                      const _InfoRow(
                          icon: Icons.accessible,
                          text: 'Acceso para sillas de ruedas',
                          iconColor: AppColors.greenConfirm),
                    if (center.availableSlots > 0)
                      _InfoRow(
                          icon: Icons.event_available,
                          text: '${center.availableSlots} cupos disponibles',
                          iconColor: AppColors.greenConfirm),
                    const SizedBox(height: 14),

                    // Services chips
                    if (center.services.isNotEmpty) ...[
                      const Text(
                        'Servicios',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: center.services
                            .take(10)
                            .map((s) => Chip(
                                  label: Text(s,
                                      style: const TextStyle(fontSize: 12)),
                                  backgroundColor:
                                      AppColors.bluePrimary.withValues(alpha: 0.1),
                                  side: BorderSide.none,
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: _ActionButton(
                            label: 'Pedir cita',
                            icon: Icons.calendar_month,
                            color: AppColors.bluePrimary,
                            onTap: onBookAppointment ?? () {},
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ActionButton(
                            label: 'Cómo llegar',
                            icon: Icons.directions,
                            color: AppColors.greenConfirm,
                            onTap: onGetDirections ?? () => _openMaps(center),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (center.phone.isNotEmpty)
                          Expanded(
                            child: _ActionButton(
                              label: 'Llamar',
                              icon: Icons.call,
                              color: AppColors.greenConfirm,
                              outlined: true,
                              onTap: () => _call(center.phone),
                            ),
                          ),
                        if (center.phone.isNotEmpty) const SizedBox(width: 10),
                        Expanded(
                          child: _ActionButton(
                            label: 'Compartir',
                            icon: Icons.share,
                            color: AppColors.bluePrimary,
                            outlined: true,
                            onTap: () => _share(context, center),
                          ),
                        ),
                      ],
                    ),
                    if (center.emergencyAvailable) ...[
                      const SizedBox(height: 10),
                      _ActionButton(
                        label: 'Emergencias — Llamar al ${MapsConfig.emergencyPhone}',
                        icon: Icons.emergency,
                        color: AppColors.redEmergency,
                        onTap: () => _call(MapsConfig.emergencyPhone),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatHours(Map<String, String> hours) {
    if (hours.isEmpty) return 'Horario no disponible';
    return hours.entries.map((e) => '${e.key}: ${e.value}').join(' | ');
  }

  void _call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }

  void _openMaps(GisCenterEntity c) async {
    final uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${c.latitude},${c.longitude}');
    if (await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _share(BuildContext context, GisCenterEntity c) {
    // share_plus would be used here in production
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${c.name} — ${c.address}'),
        action: SnackBarAction(label: 'OK', onPressed: () {}),
      ),
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _LevelBadge extends StatelessWidget {
  final String level;
  const _LevelBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    Color color;
    if (level.toLowerCase().contains('tercer')) {
      color = AppColors.redEmergency;
    } else if (level.toLowerCase().contains('segundo')) {
      color = AppColors.bluePrimary;
    } else {
      color = AppColors.greenConfirm;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        level.replaceAll('Nivel', 'N.').replaceAll('  ', ' '),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final CenterStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case CenterStatus.available:
        color = AppColors.greenConfirm;
        label = 'Disponible';
      case CenterStatus.limited:
        color = AppColors.yellowVoice;
        label = 'Cupos limitados';
      case CenterStatus.full:
        color = AppColors.redEmergency;
        label = 'Sin cupos';
      case CenterStatus.closed:
        color = AppColors.textSecondary;
        label = 'Cerrado';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color iconColor;
  final VoidCallback? onTap;

  const _InfoRow({
    required this.icon,
    required this.text,
    this.iconColor = AppColors.textSecondary,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 13,
                  color: onTap != null
                      ? AppColors.bluePrimary
                      : AppColors.textPrimary,
                  decoration:
                      onTap != null ? TextDecoration.underline : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool outlined;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : color,
          borderRadius: BorderRadius.circular(14),
          border: outlined ? Border.all(color: color, width: 1.5) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: outlined ? color : Colors.white, size: 18),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: outlined ? color : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
