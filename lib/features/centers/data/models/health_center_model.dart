import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/health_center.dart';
import '../../domain/entities/health_center_entity.dart';

class HealthCenterModel extends HealthCenterEntity {
  const HealthCenterModel({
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
  });

  factory HealthCenterModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return HealthCenterModel(
      id: doc.id,
      name: d['name'] as String? ?? '',
      municipality: d['municipality'] as String? ?? '',
      zone: d['zone'] as String? ?? '',
      latitude: (d['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (d['longitude'] as num?)?.toDouble() ?? 0.0,
      services: List<String>.from(d['services'] ?? []),
      phone: d['phone'] as String? ?? '',
      openingHours: Map<String, String>.from(d['openingHours'] ?? {}),
      emergencyAvailable: d['emergencyAvailable'] as bool? ?? false,
      imageUrl: d['imageUrl'] as String?,
      level: d['level'] as String? ?? 'Primer nivel',
      type: d['type'] as String? ?? 'Centro de salud',
      hasWheelchairAccess: d['hasWheelchairAccess'] as bool? ?? false,
      isOpen: d['isOpen'] as bool? ?? true,
      rating: (d['rating'] as num?)?.toDouble(),
      address: d['address'] as String? ?? '',
      schedule: d['schedule'] as String? ?? '',
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'municipality': municipality,
        'zone': zone,
        'latitude': latitude,
        'longitude': longitude,
        'services': services,
        'phone': phone,
        'openingHours': openingHours,
        'emergencyAvailable': emergencyAvailable,
        'imageUrl': imageUrl,
        'level': level,
        'type': type,
        'hasWheelchairAccess': hasWheelchairAccess,
        'isOpen': isOpen,
        'rating': rating,
        'address': address,
        'schedule': schedule,
      };

  HealthCenterModel withDistance(double km) => HealthCenterModel(
        id: id,
        name: name,
        municipality: municipality,
        zone: zone,
        latitude: latitude,
        longitude: longitude,
        services: services,
        phone: phone,
        openingHours: openingHours,
        emergencyAvailable: emergencyAvailable,
        imageUrl: imageUrl,
        level: level,
        type: type,
        hasWheelchairAccess: hasWheelchairAccess,
        distanceKm: km,
        isOpen: isOpen,
        rating: rating,
        address: address,
        schedule: schedule,
      );

  HealthCenter toHealthCenter() => HealthCenter(
        id: id,
        name: name,
        type: type,
        level: level,
        municipality: municipality,
        zone: zone,
        distanceKm: distanceKm ?? 0.0,
        service: services.isNotEmpty ? services.first : '',
        services: services,
        schedule: schedule.isNotEmpty
            ? schedule
            : openingHours.entries
                .map((e) => '${e.key}: ${e.value}')
                .join(', '),
        phone: phone,
        address: address,
        accessibility: hasWheelchairAccess
            ? ['Rampa de acceso', 'Silla de ruedas', 'Baño accesible']
            : [],
        rating: rating ?? 4.5,
        isOpen: isOpen,
        hasEmergency: emergencyAvailable,
        hasAccessibility: hasWheelchairAccess,
        availableTimes: const [],
      );
}
