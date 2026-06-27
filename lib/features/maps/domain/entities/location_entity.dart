import 'package:equatable/equatable.dart';

class LocationEntity extends Equatable {
  final double latitude;
  final double longitude;
  final String? address;
  final String? placeName;

  const LocationEntity({
    required this.latitude,
    required this.longitude,
    this.address,
    this.placeName,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}

class RouteEntity extends Equatable {
  final LocationEntity origin;
  final LocationEntity destination;
  final double distanceKm;
  final int durationMinutes;
  final String summary;
  final List<LocationEntity> polylinePoints;

  const RouteEntity({
    required this.origin,
    required this.destination,
    required this.distanceKm,
    required this.durationMinutes,
    required this.summary,
    this.polylinePoints = const [],
  });

  @override
  List<Object?> get props => [origin, destination, distanceKm];
}
