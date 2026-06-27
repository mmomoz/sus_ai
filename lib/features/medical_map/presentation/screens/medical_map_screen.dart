import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/maps/maps_config.dart';
import '../../../../core/services/gemini_map_service.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/gis_center_entity.dart';
import '../providers/medical_map_provider.dart';
import '../widgets/center_bottom_sheet.dart';
import '../widgets/emergency_map_overlay.dart';
import '../widgets/map_filter_bar.dart';

class MedicalMapScreen extends ConsumerStatefulWidget {
  final bool emergencyMode;
  final String? initialVoiceQuery;

  const MedicalMapScreen({
    super.key,
    this.emergencyMode = false,
    this.initialVoiceQuery,
  });

  @override
  ConsumerState<MedicalMapScreen> createState() => _MedicalMapScreenState();
}

class _MedicalMapScreenState extends ConsumerState<MedicalMapScreen> {
  GoogleMapController? _mapController;
  final Map<MarkerId, Marker> _markers = {};
  bool _showEmergencyOverlay = false;
  bool _showFilters = false;
  bool _voiceLoading = false;
  StreamSubscription<Position>? _locationSub;

  static const _initialCamera = CameraPosition(
    target: LatLng(MapsConfig.laPazLat, MapsConfig.laPazLng),
    zoom: MapsConfig.cityDefaultZoom,
  );

  @override
  void initState() {
    super.initState();
    if (widget.emergencyMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _showEmergencyOverlay = true);
        ref.read(mapFilterProvider.notifier).toggleEmergency();
      });
    }
    if (widget.initialVoiceQuery != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _classifyVoice(widget.initialVoiceQuery!);
      });
    }
    _initLocation();
  }

  @override
  void dispose() {
    _locationSub?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _initLocation() async {
    final pos = await LocationService().getCurrentPosition();
    if (pos != null && mounted) {
      ref.read(userLocationProvider.notifier).update(pos);
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(pos.latitude, pos.longitude),
          MapsConfig.nearbyZoom,
        ),
      );
    }
    // Stream updates
    _locationSub = LocationService().watchPosition().listen((pos) {
      if (mounted) ref.read(userLocationProvider.notifier).update(pos);
    });
  }

  void _buildMarkers(List<GisCenterEntity> centers) {
    _markers.clear();
    for (final c in centers) {
      if (c.latitude == 0 && c.longitude == 0) continue;
      final id = MarkerId(c.id);
      _markers[id] = Marker(
        markerId: id,
        position: LatLng(c.latitude, c.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(_markerHue(c)),
        infoWindow: InfoWindow(title: c.name, snippet: c.level),
        onTap: () => _onMarkerTap(c),
      );
    }
  }

  double _markerHue(GisCenterEntity c) {
    switch (c.markerType) {
      case CenterMarkerType.emergencyHospital:
        return BitmapDescriptor.hueMagenta;
      case CenterMarkerType.hospital:
        return BitmapDescriptor.hueRed;
      case CenterMarkerType.secondLevel:
        return BitmapDescriptor.hueBlue;
      case CenterMarkerType.childrenHospital:
        return BitmapDescriptor.hueOrange;
      case CenterMarkerType.maternalHospital:
        return BitmapDescriptor.hueRose;
      case CenterMarkerType.firstLevel:
        return BitmapDescriptor.hueGreen;
    }
  }

  void _onMarkerTap(GisCenterEntity center) {
    ref.read(selectedCenterProvider.notifier).select(center);
    _showCenterSheet(center);
  }

  void _showCenterSheet(GisCenterEntity center) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CenterBottomSheet(
        center: center,
        onGetDirections: () => _openDirections(center),
      ),
    );
  }

  void _openDirections(GisCenterEntity c) async {
    final pos = ref.read(userLocationProvider);
    String url;
    if (pos != null) {
      url = 'https://www.google.com/maps/dir/${pos.latitude},${pos.longitude}/${c.latitude},${c.longitude}';
    } else {
      url = 'https://www.google.com/maps/dir/?api=1&destination=${c.latitude},${c.longitude}';
    }
    final uri = Uri.parse(url);
    // url_launcher would open this
    debugPrint('Open directions: $uri');
  }

  Future<void> _classifyVoice(String text) async {
    setState(() => _voiceLoading = true);
    try {
      final result = await GeminiMapService().classify(text);
      if (!mounted) return;
      ref.read(mapFilterProvider.notifier).applyGeminiFilter(result.filter);
      if (result.isEmergency) {
        setState(() => _showEmergencyOverlay = true);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.explanation),
          backgroundColor: result.isEmergency
              ? AppColors.redEmergency
              : AppColors.bluePrimary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) setState(() => _voiceLoading = false);
    }
  }

  void _goToMyLocation() async {
    final pos = await LocationService().getCurrentPosition();
    if (pos != null && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(pos.latitude, pos.longitude),
          MapsConfig.nearbyZoom,
        ),
      );
      if (mounted) ref.read(userLocationProvider.notifier).update(pos);
    }
  }

  void _zoomToCenter(GisCenterEntity c) {
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(c.latitude, c.longitude),
        MapsConfig.streetZoom,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final centersAsync = ref.watch(medicalCentersProvider);

    centersAsync.whenData((centers) {
      _buildMarkers(centers);
    });

    return Scaffold(
      body: Stack(
        children: [
          // ── Google Map ──────────────────────────────────────────────────────
          GoogleMap(
            initialCameraPosition: _initialCamera,
            onMapCreated: (c) => setState(() => _mapController = c),
            markers: Set<Marker>.from(_markers.values),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            onTap: (_) {
              ref.read(selectedCenterProvider.notifier).clear();
            },
          ),

          // ── Filter bar (top) ────────────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // Back button + title
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                    child: Row(
                      children: [
                        _MapIconButton(
                          icon: Icons.arrow_back,
                          onTap: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Centros de Salud',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              shadows: [
                                Shadow(
                                    color: Colors.white,
                                    blurRadius: 4,
                                    offset: Offset(0, 0))
                              ],
                            ),
                          ),
                        ),
                        _MapIconButton(
                          icon: _showFilters
                              ? Icons.filter_list_off
                              : Icons.filter_list,
                          onTap: () =>
                              setState(() => _showFilters = !_showFilters),
                        ),
                        const SizedBox(width: 6),
                        _MapIconButton(
                          icon: Icons.mic,
                          loading: _voiceLoading,
                          onTap: _voiceLoading
                              ? null
                              : () => _showVoiceDialog(),
                        ),
                      ],
                    ),
                  ),
                  if (_showFilters) ...[
                    const SizedBox(height: 4),
                    const MapFilterBar(),
                  ],
                ],
              ),
            ),
          ),

          // ── Loading indicator ───────────────────────────────────────────────
          if (centersAsync.isLoading)
            const Positioned(
              top: 120,
              left: 0,
              right: 0,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.bluePrimary),
              ),
            ),

          // ── Error state ─────────────────────────────────────────────────────
          if (centersAsync.hasError)
            Positioned(
              top: 120,
              left: 20,
              right: 20,
              child: _ErrorBanner(
                message: 'Sin conexión. Verifica tu red.',
                onRetry: () => ref.invalidate(medicalCentersProvider),
              ),
            ),

          // ── Legend ──────────────────────────────────────────────────────────
          Positioned(
            left: 12,
            bottom: 100,
            child: _MapLegend(),
          ),

          // ── Center count ────────────────────────────────────────────────────
          centersAsync.whenOrNull(
            data: (centers) => Positioned(
              bottom: 100,
              right: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x18000000),
                        blurRadius: 6,
                        offset: Offset(0, 2))
                  ],
                ),
                child: Text(
                  '${centers.length} centros',
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary),
                ),
              ),
            ),
          ) ?? const SizedBox.shrink(),

          // ── FABs ────────────────────────────────────────────────────────────
          Positioned(
            bottom: 24,
            right: 12,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'location',
                  backgroundColor: Colors.white,
                  onPressed: _goToMyLocation,
                  child: const Icon(Icons.my_location,
                      color: AppColors.bluePrimary),
                ),
                const SizedBox(height: 10),
                FloatingActionButton(
                  heroTag: 'emergency',
                  backgroundColor: AppColors.redEmergency,
                  onPressed: () =>
                      setState(() => _showEmergencyOverlay = true),
                  child: const Icon(Icons.emergency, color: Colors.white),
                ),
              ],
            ),
          ),

          // ── Emergency overlay ───────────────────────────────────────────────
          if (_showEmergencyOverlay)
            Positioned.fill(
              child: EmergencyMapOverlay(
                onClose: () => setState(() => _showEmergencyOverlay = false),
                onNavigate: (c) {
                  setState(() => _showEmergencyOverlay = false);
                  _zoomToCenter(c);
                  Future.delayed(const Duration(milliseconds: 400), () {
                    if (mounted) _showCenterSheet(c);
                  });
                },
              ),
            ),
        ],
      ),
    );
  }

  void _showVoiceDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.mic, color: AppColors.bluePrimary),
            SizedBox(width: 8),
            Text('¿Qué necesita?'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Ej: necesito pediatría, tengo una emergencia…',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
              onSubmitted: (text) {
                Navigator.pop(ctx);
                if (text.isNotEmpty) _classifyVoice(text);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.bluePrimary),
            onPressed: () {
              Navigator.pop(ctx);
              if (controller.text.isNotEmpty) {
                _classifyVoice(controller.text);
              }
            },
            child:
                const Text('Buscar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ── Small helpers ──────────────────────────────────────────────────────────────

class _MapIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool loading;

  const _MapIconButton({
    required this.icon,
    this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
                color: Color(0x18000000),
                blurRadius: 6,
                offset: Offset(0, 2))
          ],
        ),
        child: loading
            ? const Padding(
                padding: EdgeInsets.all(10),
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColors.bluePrimary),
              )
            : Icon(icon, size: 20, color: AppColors.textPrimary),
      ),
    );
  }
}

class _MapLegend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2))
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LegendRow(color: Color(0xFF008000), label: '1er Nivel'),
          _LegendRow(color: Colors.blue, label: '2do Nivel'),
          _LegendRow(color: Colors.red, label: '3er Nivel'),
          _LegendRow(color: Colors.purple, label: 'Emergencias'),
          _LegendRow(color: Colors.orange, label: 'Infantil'),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendRow({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.redEmergency.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: AppColors.redEmergency, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textPrimary)),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Reintentar',
                style: TextStyle(color: AppColors.bluePrimary)),
          ),
        ],
      ),
    );
  }
}
