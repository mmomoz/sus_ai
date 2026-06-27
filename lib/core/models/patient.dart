class Patient {
  final String id;
  final String name;
  final String ci;
  final String birthDate;
  final String phone;
  final String department;
  final String municipality;
  final String zone;
  final String address;
  final String suggestedCenter;
  final String emergencyContactName;
  final String emergencyContactPhone;

  const Patient({
    required this.id,
    required this.name,
    required this.ci,
    required this.birthDate,
    required this.phone,
    this.department = 'La Paz',
    required this.municipality,
    required this.zone,
    this.address = '',
    required this.suggestedCenter,
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
  });
}
