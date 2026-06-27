import 'package:shared_preferences/shared_preferences.dart';

enum UserMode { general, accessible }

class UserModeStorage {
  static const String _key = 'selected_user_mode';

  static Future<void> save(UserMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }

  static Future<UserMode?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);
    if (value == null) return null;
    return UserMode.values.firstWhere(
      (m) => m.name == value,
      orElse: () => UserMode.general,
    );
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
