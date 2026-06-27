class Validators {
  Validators._();

  static bool isValidCi(String ci) {
    final cleaned = ci.replaceAll(RegExp(r'\s'), '');
    return RegExp(r'^\d{7,10}$').hasMatch(cleaned);
  }

  static bool isValidPhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[\s\-()]'), '');
    // Bolivia: 7 or 8 digits, starting with 6, 7, or 2-4 (landline)
    return RegExp(r'^[2-9]\d{6,7}$').hasMatch(cleaned);
  }

  static bool isValidBirthDate(String dateStr) {
    try {
      final parts = dateStr.split('-');
      if (parts.length != 3) return false;
      final date = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      final now = DateTime.now();
      // Must be between 0 and 120 years old
      return date.isBefore(now) &&
          date.isAfter(now.subtract(const Duration(days: 365 * 120)));
    } catch (_) {
      return false;
    }
  }

  static bool isNotEmpty(String? value) =>
      value != null && value.trim().isNotEmpty;

  static bool isValidEmail(String email) =>
      RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$').hasMatch(email);

  static bool isValidLatitude(double lat) => lat >= -90 && lat <= 90;
  static bool isValidLongitude(double lng) => lng >= -180 && lng <= 180;

  static String? validateCi(String? value) {
    if (value == null || value.isEmpty) return 'El CI es requerido';
    if (!isValidCi(value)) return 'CI inválido (7-10 dígitos)';
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) return 'El teléfono es requerido';
    if (!isValidPhone(value)) return 'Teléfono inválido';
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) return '$fieldName es requerido';
    return null;
  }
}
