import 'package:dartz/dartz.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_datasource.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource _dataSource;

  UserRepositoryImpl(this._dataSource);

  @override
  Future<AppResult<UserEntity>> getUserProfile(String uid) async {
    try {
      final model = await _dataSource.getUserProfile(uid);
      return Right(model);
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(message: e.message, code: e.code));
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      AppLogger.e('getUserProfile unexpected error', e);
      return Left(UnexpectedFailure(message: 'Error inesperado'));
    }
  }

  @override
  Future<AppResult<UserEntity>> createUserProfile(UserEntity user) async {
    try {
      final model = _toModel(user);
      final result = await _dataSource.createUserProfile(model);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al crear el perfil'));
    }
  }

  @override
  Future<AppResult<UserEntity>> updateUserProfile(UserEntity user) async {
    try {
      final model = _toModel(user);
      final result = await _dataSource.updateUserProfile(model);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al actualizar el perfil'));
    }
  }

  @override
  Future<AppResult<bool>> verifySusPatient({
    required String ci,
    required DateTime birthDate,
  }) async {
    try {
      final verified = await _dataSource.verifySusPatient(ci: ci, birthDate: birthDate);
      return Right(verified);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error en la verificación SUS'));
    }
  }

  @override
  Future<AppResult<void>> deleteUserProfile(String uid) async {
    try {
      await _dataSource.deleteUserProfile(uid);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al eliminar el perfil'));
    }
  }

  @override
  Stream<UserEntity?> watchUserProfile(String uid) =>
      _dataSource.watchUserProfile(uid);

  UserModel _toModel(UserEntity e) => UserModel(
        uid: e.uid,
        ci: e.ci,
        fullName: e.fullName,
        birthDate: e.birthDate,
        phone: e.phone,
        gender: e.gender,
        role: e.role,
        municipality: e.municipality,
        zone: e.zone,
        preferredCenter: e.preferredCenter,
        preferredLanguage: e.preferredLanguage,
        visionAccessibility: e.visionAccessibility,
        hearingAccessibility: e.hearingAccessibility,
        wheelchairAccessibility: e.wheelchairAccessibility,
        chronicDiseases: e.chronicDiseases,
        emergencyContact: e.emergencyContact,
        caregiverId: e.caregiverId,
        createdAt: e.createdAt,
        updatedAt: DateTime.now(),
        lastLogin: e.lastLogin,
      );
}
