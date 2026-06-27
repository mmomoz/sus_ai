import 'package:dartz/dartz.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _dataSource;

  AuthRepositoryImpl(this._dataSource);

  @override
  Stream<AuthUserEntity?> get authStateChanges => _dataSource.authStateChanges;

  @override
  AuthUserEntity? get currentUser => _dataSource.currentUser;

  @override
  Future<AppResult<AuthUserEntity>> signInAnonymously() async {
    try {
      final model = await _dataSource.signInAnonymously();
      return Right(model);
    } on AuthException catch (e) {
      AppLogger.e('signInAnonymously failed', e);
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error inesperado al iniciar sesión'));
    }
  }

  @override
  Future<AppResult<String>> sendPhoneVerificationCode(String phoneNumber) async {
    try {
      final id = await _dataSource.sendPhoneVerificationCode(phoneNumber);
      return Right(id);
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'No se pudo enviar el código SMS'));
    }
  }

  @override
  Future<AppResult<AuthUserEntity>> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final model = await _dataSource.verifyPhoneCode(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      return Right(model);
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al verificar el código'));
    }
  }

  @override
  Future<AppResult<AuthUserEntity>> signInWithGoogle() async {
    // TODO: implement Google Sign-In with google_sign_in package
    return Left(const AuthFailure(message: 'Google Sign-In aún no implementado'));
  }

  @override
  Future<AppResult<void>> signOut() async {
    try {
      await _dataSource.signOut();
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al cerrar sesión'));
    }
  }
}
