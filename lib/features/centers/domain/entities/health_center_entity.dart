import 'package:equatable/equatable.dart';

class HealthCenterEntity extends Equatable {
  final String id;
  final String name;
  final String municipality;
  final String zone;
  final double latitude;
  final double longitude;
  final List<String> services;
  final String phone;
  final Map<String, String> openingHours;
  final bool emergencyAvailable;
  final String? imageUrl;
  final String level;
  final String type;
  final bool hasWheelchairAccess;
  final double? distanceKm;
  final bool isOpen;
  final double? rating;
  final String address;
  final String schedule;

  const HealthCenterEntity({
    required this.id,
    required this.name,
    required this.municipality,
    required this.zone,
    required this.latitude,
    required this.longitude,
    required this.services,
    required this.phone,
    required this.openingHours,
    required this.emergencyAvailable,
    this.imageUrl,
    required this.level,
    required this.type,
    this.hasWheelchairAccess = false,
    this.distanceKm,
    this.isOpen = true,
    this.rating,
    this.address = '',
    this.schedule = '',
  });

  bool offersService(String service) =>
      services.any((s) => s.toLowerCase().contains(service.toLowerCase()));

  @override
  List<Object?> get props => [id, name, municipality];
}

