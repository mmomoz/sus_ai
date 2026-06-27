class HealthCenter {
  final String id;
  final String name;
  final String type;
  final String level;
  final String department;
  final String municipality;
  final String zone;
  final double distanceKm;
  final String service;
  final List<String> services;
  final String schedule;
  final String phone;
  final String address;
  final List<String> accessibility;
  final double rating;
  final bool isOpen;
  final bool hasEmergency;
  final bool hasAccessibility;
  final List<String> availableTimes;

  const HealthCenter({
    required this.id,
    required this.name,
    required this.type,
    this.level = 'Primer nivel',
    this.department = 'La Paz',
    this.municipality = 'La Paz',
    required this.zone,
    required this.distanceKm,
    required this.service,
    this.services = const [],
    required this.schedule,
    required this.phone,
    required this.address,
    this.accessibility = const [],
    this.rating = 4.5,
    this.isOpen = true,
    this.hasEmergency = false,
    this.hasAccessibility = true,
    this.availableTimes = const [],
  });
}
