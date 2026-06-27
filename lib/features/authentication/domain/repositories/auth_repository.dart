import '../../../../shared/models/result.dart';
import '../entities/auth_user_entity.dart';

abstract class AuthRepository {
  Stream<AuthUserEntity?> get authStateChanges;

  Future<AppResult<AuthUserEntity>> signInAnonymously();

  Future<AppResult<String>> sendPhoneVerificationCode(String phoneNumber);

  Future<AppResult<AuthUserEntity>> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  });

  Future<AppResult<AuthUserEntity>> signInWithGoogle();

  Future<AppResult<void>> signOut();

  AuthUserEntity? get currentUser;
}
