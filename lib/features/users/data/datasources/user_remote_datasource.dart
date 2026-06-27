import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/firestore_constants.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/user_model.dart';

abstract class UserRemoteDataSource {
  Future<UserModel> getUserProfile(String uid);
  Future<UserModel> createUserProfile(UserModel user);
  Future<UserModel> updateUserProfile(UserModel user);
  Future<bool> verifySusPatient({required String ci, required DateTime birthDate});
  Future<void> deleteUserProfile(String uid);
  Stream<UserModel?> watchUserProfile(String uid);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final FirebaseFirestore _db;

  UserRemoteDataSourceImpl(this._db);

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestoreConstants.users);

  @override
  Future<UserModel> getUserProfile(String uid) async {
    try {
      final doc = await _col.doc(uid).get();
      if (!doc.exists) {
        throw NotFoundException(message: 'Perfil no encontrado', code: 'not-found');
      }
      return UserModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw DatabaseException(message: e.message ?? 'Error al obtener perfil', code: e.code);
    }
  }

  @override
  Future<UserModel> createUserProfile(UserModel user) async {
    try {
      await _col.doc(user.uid).set(user.toFirestore());
      AppLogger.firebase('User profile created: ${user.uid}');
      return user;
    } on FirebaseException catch (e) {
      throw DatabaseException(message: e.message ?? 'Error al crear perfil', code: e.code);
    }
  }

  @override
  Future<UserModel> updateUserProfile(UserModel user) async {
    try {
      final data = user.toFirestore();
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _col.doc(user.uid).update(data);
      return user;
    } on FirebaseException catch (e) {
      throw DatabaseException(message: e.message ?? 'Error al actualizar perfil', code: e.code);
    }
  }

  @override
  Future<bool> verifySusPatient({
    required String ci,
    required DateTime birthDate,
  }) async {
    try {
      // Query the SUS registry by CI and birth date
      final query = await _col
          .where('ci', isEqualTo: ci)
          .where('birthDate', isEqualTo: Timestamp.fromDate(birthDate))
          .limit(1)
          .get();
      return query.docs.isNotEmpty;
    } on FirebaseException catch (e) {
      throw DatabaseException(message: e.message ?? 'Error en verificación', code: e.code);
    }
  }

  @override
  Future<void> deleteUserProfile(String uid) async {
    await _col.doc(uid).delete();
  }

  @override
  Stream<UserModel?> watchUserProfile(String uid) {
    return _col.doc(uid).snapshots().map(
          (doc) => doc.exists ? UserModel.fromFirestore(doc) : null,
        );
  }
}
