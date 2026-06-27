import 'package:equatable/equatable.dart';

enum MapSortBy { distance, name, level, rating }

class MapFilterEntity extends Equatable {
  final List<String> selectedLevels;
  final List<String> selectedServices;
  final String? selectedMunicipality;
  final String? selectedHealthNetwork;
  final String? selectedDepartment;
  final bool onlyOpen;
  final bool onlyEmergency;
  final bool onlyWheelchair;
  final bool onlyWithSlots;
  final double? maxDistanceKm;
  final String searchQuery;
  final MapSortBy sortBy;

  const MapFilterEntity({
    this.selectedLevels = const [],
    this.selectedServices = const [],
    this.selectedMunicipality,
    this.selectedHealthNetwork,
    this.selectedDepartment,
    this.onlyOpen = false,
    this.onlyEmergency = false,
    this.onlyWheelchair = false,
    this.onlyWithSlots = false,
    this.maxDistanceKm,
    this.searchQuery = '',
    this.sortBy = MapSortBy.distance,
  });

  bool get hasActiveFilters =>
      selectedLevels.isNotEmpty ||
      selectedServices.isNotEmpty ||
      selectedMunicipality != null ||
      selectedHealthNetwork != null ||
      selectedDepartment != null ||
      onlyOpen ||
      onlyEmergency ||
      onlyWheelchair ||
      onlyWithSlots ||
      maxDistanceKm != null ||
      searchQuery.isNotEmpty;

  MapFilterEntity copyWith({
    List<String>? selectedLevels,
    List<String>? selectedServices,
    String? selectedMunicipality,
    String? selectedHealthNetwork,
    String? selectedDepartment,
    bool? onlyOpen,
    bool? onlyEmergency,
    bool? onlyWheelchair,
    bool? onlyWithSlots,
    double? maxDistanceKm,
    String? searchQuery,
    MapSortBy? sortBy,
    bool clearMunicipality = false,
    bool clearHealthNetwork = false,
    bool clearDepartment = false,
    bool clearDistance = false,
  }) {
    return MapFilterEntity(
      selectedLevels: selectedLevels ?? this.selectedLevels,
      selectedServices: selectedServices ?? this.selectedServices,
      selectedMunicipality:
          clearMunicipality ? null : (selectedMunicipality ?? this.selectedMunicipality),
      selectedHealthNetwork:
          clearHealthNetwork ? null : (selectedHealthNetwork ?? this.selectedHealthNetwork),
      selectedDepartment:
          clearDepartment ? null : (selectedDepartment ?? this.selectedDepartment),
      onlyOpen: onlyOpen ?? this.onlyOpen,
      onlyEmergency: onlyEmergency ?? this.onlyEmergency,
      onlyWheelchair: onlyWheelchair ?? this.onlyWheelchair,
      onlyWithSlots: onlyWithSlots ?? this.onlyWithSlots,
      maxDistanceKm: clearDistance ? null : (maxDistanceKm ?? this.maxDistanceKm),
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  MapFilterEntity reset() => const MapFilterEntity();

  @override
  List<Object?> get props => [
        selectedLevels,
        selectedServices,
        selectedMunicipality,
        selectedHealthNetwork,
        selectedDepartment,
        onlyOpen,
        onlyEmergency,
        onlyWheelchair,
        onlyWithSlots,
        maxDistanceKm,
        searchQuery,
        sortBy,
      ];
}
