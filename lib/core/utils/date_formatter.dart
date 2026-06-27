import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _displayFull = DateFormat("EEEE d 'de' MMMM 'de' yyyy", 'es');
  static final DateFormat _displayShort = DateFormat('dd/MM/yyyy', 'es');
  static final DateFormat _displayTime = DateFormat('HH:mm', 'es');
  static final DateFormat _iso = DateFormat('yyyy-MM-dd');
  static final DateFormat _firestoreKey = DateFormat('yyyyMMdd');

  static String toDisplayFull(DateTime date) => _displayFull.format(date);
  static String toDisplayShort(DateTime date) => _displayShort.format(date);
  static String toDisplayTime(DateTime date) => _displayTime.format(date);
  static String toIso(DateTime date) => _iso.format(date);
  static String toFirestoreKey(DateTime date) => _firestoreKey.format(date);

  static String toRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = target.difference(today).inDays;

    if (diff == 0) return 'Hoy';
    if (diff == 1) return 'Mañana';
    if (diff == -1) return 'Ayer';
    if (diff > 0 && diff < 7) return 'En $diff días';
    return toDisplayFull(date);
  }

  static String appointmentDisplay(DateTime date, String time) =>
      '${toRelative(date)} a las $time';

  static DateTime? tryParse(String value) {
    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }

  static int ageFromBirthDate(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }
}
