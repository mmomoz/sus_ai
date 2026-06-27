import '../../../../shared/models/result.dart';
import '../entities/user_entity.dart';

abstract class UserRepository {
  Future<AppResult<UserEntity>> getUserProfile(String uid);
  Future<AppResult<UserEntity>> createUserProfile(UserEntity user);
  Future<AppResult<UserEntity>> updateUserProfile(UserEntity user);
  Future<AppResult<bool>> verifySusPatient({required String ci, required DateTime birthDate});
  Future<AppResult<void>> deleteUserProfile(String uid);
  Stream<UserEntity?> watchUserProfile(String uid);
}
