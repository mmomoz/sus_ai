import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/users/data/models/user_model.dart';

class UserSessionNotifier extends StateNotifier<UserModel?> {
  UserSessionNotifier() : super(null);

  void setUser(UserModel user) => state = user;
  void clearUser() => state = null;
}

final userSessionProvider =
    StateNotifierProvider<UserSessionNotifier, UserModel?>(
  (ref) => UserSessionNotifier(),
);

// Login por CI + fecha de nacimiento
final loginByciAndBirthProvider = Provider((ref) => _loginByCiAndBirth);

Future<UserModel?> _loginByCiAndBirth({
  required FirebaseFirestore db,
  required String ci,
  required DateTime birthDate,
}) async {
  final start = DateTime(birthDate.year, birthDate.month, birthDate.day);
  final end = start.add(const Duration(days: 1));
  final snap = await db
      .collection('users')
      .where('ci', isEqualTo: ci)
      .where('birthDate', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
      .where('birthDate', isLessThan: Timestamp.fromDate(end))
      .limit(1)
      .get();
  if (snap.docs.isEmpty) return null;
  return UserModel.fromFirestore(snap.docs.first);
}

// Login alternativo por CI + teléfono
Future<UserModel?> loginByCiAndPhone({
  required FirebaseFirestore db,
  required String ci,
  required String phone,
}) async {
  final snap = await db
      .collection('users')
      .where('ci', isEqualTo: ci)
      .where('phone', isEqualTo: phone)
      .limit(1)
      .get();
  if (snap.docs.isEmpty) return null;
  return UserModel.fromFirestore(snap.docs.first);
}
