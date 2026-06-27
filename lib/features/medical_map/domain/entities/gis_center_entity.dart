import '../../../../features/centers/domain/entities/health_center_entity.dart';

enum CenterMarkerType {
  firstLevel,
  secondLevel,
  hospital,
  emergencyHospital,
  childrenHospital,
  maternalHospital,
}

enum CenterStatus { available, limited, full, closed }

class GisCenterEntity extends HealthCenterEntity {
  final String officialCode;
  final String healthNetwork;
  final String department;
  final String macrodistrict;
  final String reference;
  final String email;
  final bool parkingAvailable;
  final bool visionAccessibility;
  final bool active;
  final CenterStatus currentStatus;
  final int availableSlots;
  final int activeDoctors;

  const GisCenterEntity({
    required super.id,
    required super.name,
    required super.municipality,
    required super.zone,
    required super.latitude,
    required super.longitude,
    required super.services,
    required super.phone,
    required super.openingHours,
    required super.emergencyAvailable,
    super.imageUrl,
    required super.level,
    required super.type,
    super.hasWheelchairAccess = false,
    super.distanceKm,
    super.isOpen = true,
    super.rating,
    super.address = '',
    super.schedule = '',
    required this.officialCode,
    required this.healthNetwork,
    required this.department,
    this.macrodistrict = '',
    this.reference = '',
    this.email = '',
    this.parkingAvailable = false,
    this.visionAccessibility = false,
    this.active = true,
    this.currentStatus = CenterStatus.available,
    this.availableSlots = 0,
    this.activeDoctors = 0,
  });

  bool get isAvailable => currentStatus == CenterStatus.available;
  bool get isLimited => currentStatus == CenterStatus.limited;
  bool get isFull => currentStatus == CenterStatus.full;
  bool get isClosed => currentStatus == CenterStatus.closed || !isOpen;

  CenterMarkerType get markerType {
    final n = name.toLowerCase();
    if (emergencyAvailable && level.toLowerCase().contains('tercer')) {
      return CenterMarkerType.emergencyHospital;
    }
    if (n.contains('infantil') || n.contains('niño') || n.contains('nino')) {
      return CenterMarkerType.childrenHospital;
    }
    if (n.contains('mujer') || n.contains('materno') || n.contains('matern')) {
      return CenterMarkerType.maternalHospital;
    }
    if (level.toLowerCase().contains('tercer')) return CenterMarkerType.hospital;
    if (level.toLowerCase().contains('segundo')) return CenterMarkerType.secondLevel;
    if (emergencyAvailable) return CenterMarkerType.emergencyHospital;
    return CenterMarkerType.firstLevel;
  }

  String get statusLabel {
    switch (currentStatus) {
      case CenterStatus.available:
        return 'Disponible';
      case CenterStatus.limited:
        return 'Cupos limitados';
      case CenterStatus.full:
        return 'Sin cupos';
      case CenterStatus.closed:
        return 'Cerrado';
    }
  }

  GisCenterEntity copyWith({
    double? distanceKm,
    CenterStatus? currentStatus,
    int? availableSlots,
    int? activeDoctors,
    bool? isOpen,
  }) {
    return GisCenterEntity(
      id: id,
      officialCode: officialCode,
      name: name,
      healthNetwork: healthNetwork,
      department: department,
      municipality: municipality,
      macrodistrict: macrodistrict,
      zone: zone,
      address: address,
      reference: reference,
      latitude: latitude,
      longitude: longitude,
      phone: phone,
      email: email,
      openingHours: openingHours,
      emergencyAvailable: emergencyAvailable,
      hasWheelchairAccess: hasWheelchairAccess,
      visionAccessibility: visionAccessibility,
      parkingAvailable: parkingAvailable,
      imageUrl: imageUrl,
      active: active,
      services: services,
      currentStatus: currentStatus ?? this.currentStatus,
      level: level,
      type: type,
      isOpen: isOpen ?? this.isOpen,
      rating: rating,
      schedule: schedule,
      distanceKm: distanceKm ?? this.distanceKm,
      availableSlots: availableSlots ?? this.availableSlots,
      activeDoctors: activeDoctors ?? this.activeDoctors,
    );
  }

  @override
  List<Object?> get props => [id, name, municipality, latitude, longitude];
}
