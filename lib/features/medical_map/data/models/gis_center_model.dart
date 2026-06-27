import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/gis_center_entity.dart';

class GisCenterModel extends GisCenterEntity {
  const GisCenterModel({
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
    super.hasWheelchairAccess,
    super.distanceKm,
    super.isOpen,
    super.rating,
    super.address,
    super.schedule,
    required super.officialCode,
    required super.healthNetwork,
    required super.department,
    super.macrodistrict,
    super.reference,
    super.email,
    super.parkingAvailable,
    super.visionAccessibility,
    super.active,
    super.currentStatus,
    super.availableSlots,
    super.activeDoctors,
  });

  factory GisCenterModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;

    CenterStatus parseStatus(String? s) {
      switch (s) {
        case 'limited':
          return CenterStatus.limited;
        case 'full':
          return CenterStatus.full;
        case 'closed':
          return CenterStatus.closed;
        default:
          return CenterStatus.available;
      }
    }

    // Support both 'latitude'/'longitude' and 'lat'/'lng' field names
    final lat = (d['latitude'] as num?)?.toDouble() ??
        (d['lat'] as num?)?.toDouble() ??
        0.0;
    final lng = (d['longitude'] as num?)?.toDouble() ??
        (d['lng'] as num?)?.toDouble() ??
        0.0;

    return GisCenterModel(
      id: doc.id,
      officialCode: d['officialCode'] as String? ?? doc.id,
      name: d['name'] as String? ?? '',
      healthNetwork: d['healthNetwork'] as String? ?? d['redSalud'] as String? ?? '',
      department: d['department'] as String? ?? d['departamento'] as String? ?? 'La Paz',
      municipality: d['municipality'] as String? ?? '',
      macrodistrict: d['macrodistrict'] as String? ?? '',
      zone: d['zone'] as String? ?? '',
      address: d['address'] as String? ?? '',
      reference: d['reference'] as String? ?? '',
      latitude: lat,
      longitude: lng,
      phone: d['phone'] as String? ?? '',
      email: d['email'] as String? ?? '',
      openingHours: Map<String, String>.from(d['openingHours'] ?? {}),
      emergencyAvailable: d['emergencyAvailable'] as bool? ?? false,
      hasWheelchairAccess:
          d['wheelchairAccessible'] as bool? ?? d['hasWheelchairAccess'] as bool? ?? false,
      visionAccessibility: d['visionAccessibility'] as bool? ?? false,
      parkingAvailable: d['parkingAvailable'] as bool? ?? false,
      imageUrl: d['imageUrl'] as String?,
      active: d['active'] as bool? ?? true,
      services: List<String>.from(d['services'] ?? []),
      currentStatus: parseStatus(d['currentStatus'] as String?),
      level: d['level'] as String? ?? 'Primer Nivel',
      type: d['type'] as String? ?? 'Centro de Salud',
      isOpen: d['isOpen'] as bool? ?? true,
      rating: (d['rating'] as num?)?.toDouble(),
      schedule: d['schedule'] as String? ?? '',
      availableSlots: (d['availableSlots'] as num?)?.toInt() ?? 0,
      activeDoctors: (d['activeDoctors'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'officialCode': officialCode,
        'name': name,
        'healthNetwork': healthNetwork,
        'department': department,
        'municipality': municipality,
        'macrodistrict': macrodistrict,
        'zone': zone,
        'address': address,
        'reference': reference,
        'latitude': latitude,
        'longitude': longitude,
        'phone': phone,
        'email': email,
        'openingHours': openingHours,
        'emergencyAvailable': emergencyAvailable,
        'wheelchairAccessible': hasWheelchairAccess,
        'visionAccessibility': visionAccessibility,
        'parkingAvailable': parkingAvailable,
        'imageUrl': imageUrl,
        'active': active,
        'services': services,
        'currentStatus': _statusToString(currentStatus),
        'level': level,
        'type': type,
        'isOpen': isOpen,
        'rating': rating,
        'schedule': schedule,
        'availableSlots': availableSlots,
        'activeDoctors': activeDoctors,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  static String _statusToString(CenterStatus s) {
    switch (s) {
      case CenterStatus.available:
        return 'available';
      case CenterStatus.limited:
        return 'limited';
      case CenterStatus.full:
        return 'full';
      case CenterStatus.closed:
        return 'closed';
    }
  }

  GisCenterModel withDistance(double km) => GisCenterModel(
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
        currentStatus: currentStatus,
        level: level,
        type: type,
        isOpen: isOpen,
        rating: rating,
        schedule: schedule,
        distanceKm: km,
        availableSlots: availableSlots,
        activeDoctors: activeDoctors,
      );
}
