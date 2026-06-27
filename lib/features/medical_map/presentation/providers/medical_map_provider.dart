import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/services/gemini_map_service.dart';
import '../../../../core/services/location_service.dart';
import '../../data/datasources/medical_map_datasource.dart';
import '../../data/repositories/medical_map_repository_impl.dart';
import '../../domain/entities/gis_center_entity.dart';
import '../../domain/entities/map_filter_entity.dart';
import '../../domain/repositories/medical_map_repository.dart';

// ── Repository & datasource providers ─────────────────────────────────────────

final medicalMapDatasourceProvider = Provider<MedicalMapDatasource>(
  (_) => MedicalMapDatasource(),
);

final medicalMapRepositoryProvider = Provider<MedicalMapRepository>(
  (ref) => MedicalMapRepositoryImpl(ref.read(medicalMapDatasourceProvider)),
);

// ── User location ──────────────────────────────────────────────────────────────

final userLocationProvider =
    StateNotifierProvider<UserLocationNotifier, Position?>(
  (_) => UserLocationNotifier(),
);

class UserLocationNotifier extends StateNotifier<Position?> {
  UserLocationNotifier() : super(null);

  Future<void> fetch() async {
    final pos = await LocationService().getCurrentPosition();
    state = pos;
  }

  void update(Position pos) => state = pos;
}

// ── Filter state ───────────────────────────────────────────────────────────────

final mapFilterProvider =
    StateNotifierProvider<MapFilterNotifier, MapFilterEntity>(
  (_) => MapFilterNotifier(),
);

class MapFilterNotifier extends StateNotifier<MapFilterEntity> {
  MapFilterNotifier() : super(const MapFilterEntity());

  void update(MapFilterEntity filter) => state = filter;
  void reset() => state = const MapFilterEntity();

  void toggleEmergency() =>
      state = state.copyWith(onlyEmergency: !state.onlyEmergency);

  void toggleOpen() =>
      state = state.copyWith(onlyOpen: !state.onlyOpen);

  void setSearch(String q) => state = state.copyWith(searchQuery: q);

  void setService(String service) {
    final current = List<String>.from(state.selectedServices);
    if (current.contains(service)) {
      current.remove(service);
    } else {
      current.add(service);
    }
    state = state.copyWith(selectedServices: current);
  }

  void setLevel(String level) {
    final current = List<String>.from(state.selectedLevels);
    if (current.contains(level)) {
      current.remove(level);
    } else {
      current.add(level);
    }
    state = state.copyWith(selectedLevels: current);
  }

  void setDepartment(String? dept) =>
      state = state.copyWith(selectedDepartment: dept, clearDepartment: dept == null);

  void setMunicipality(String? muni) =>
      state = state.copyWith(selectedMunicipality: muni, clearMunicipality: muni == null);

  void setSortBy(MapSortBy sortBy) => state = state.copyWith(sortBy: sortBy);

  void applyGeminiFilter(MapFilterEntity geminiFilter) => state = geminiFilter;
}

// ── Selected center ────────────────────────────────────────────────────────────

final selectedCenterProvider =
    StateNotifierProvider<SelectedCenterNotifier, GisCenterEntity?>(
  (_) => SelectedCenterNotifier(),
);

class SelectedCenterNotifier extends StateNotifier<GisCenterEntity?> {
  SelectedCenterNotifier() : super(null);

  void select(GisCenterEntity center) => state = center;
  void clear() => state = null;
}

// ── Favorites ──────────────────────────────────────────────────────────────────

final favoritesProvider =
    StreamProvider.family<List<String>, String>((ref, userId) {
  return ref.read(medicalMapRepositoryProvider).watchFavorites(userId);
});

// ── Centers stream (real-time) ─────────────────────────────────────────────────

final medicalCentersStreamProvider =
    StreamProvider<List<GisCenterEntity>>((ref) {
  final filter = ref.watch(mapFilterProvider);
  return ref.read(medicalMapRepositoryProvider).watchCenters(filter: filter);
});

// ── Centers future (with distance, sorted) ────────────────────────────────────

final medicalCentersProvider =
    FutureProvider<List<GisCenterEntity>>((ref) async {
  final filter = ref.watch(mapFilterProvider);
  final location = ref.watch(userLocationProvider);
  return ref.read(medicalMapRepositoryProvider).fetchCenters(
        filter: filter,
        userLat: location?.latitude,
        userLng: location?.longitude,
      );
});

// ── Nearest center (for accessible mode) ──────────────────────────────────────

final nearestCenterProvider =
    FutureProvider<GisCenterEntity?>((ref) async {
  final filter = ref.watch(mapFilterProvider);
  final location = ref.watch(userLocationProvider);
  final centers = await ref.read(medicalMapRepositoryProvider).fetchCenters(
        filter: filter.copyWith(onlyOpen: true, sortBy: MapSortBy.distance),
        userLat: location?.latitude,
        userLng: location?.longitude,
      );
  return centers.isNotEmpty ? centers.first : null;
});

// ── Emergency centers ──────────────────────────────────────────────────────────

final emergencyGisCentersProvider =
    FutureProvider<List<GisCenterEntity>>((ref) async {
  final location = ref.watch(userLocationProvider);
  return ref.read(medicalMapRepositoryProvider).fetchCenters(
        filter: const MapFilterEntity(
          onlyEmergency: true,
          onlyOpen: true,
          sortBy: MapSortBy.distance,
        ),
        userLat: location?.latitude,
        userLng: location?.longitude,
      );
});

// ── Filter options (departments, municipalities, networks) ────────────────────

final departmentsProvider = FutureProvider<List<String>>(
  (ref) => ref.read(medicalMapRepositoryProvider).fetchDepartments(),
);

final municipalitiesProvider =
    FutureProvider.family<List<String>, String?>((ref, department) {
  return ref
      .read(medicalMapRepositoryProvider)
      .fetchMunicipalities(department: department);
});

final healthNetworksProvider =
    FutureProvider.family<List<String>, String?>((ref, department) {
  return ref
      .read(medicalMapRepositoryProvider)
      .fetchHealthNetworks(department: department);
});

// ── Gemini voice classification ────────────────────────────────────────────────

final geminiMapResultProvider =
    FutureProvider.family<GeminiMapResult, String>((ref, text) async {
  return GeminiMapService().classify(text);
});
