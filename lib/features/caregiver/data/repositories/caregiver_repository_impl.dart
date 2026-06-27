import 'package:dartz/dartz.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/failures/failure.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/caregiver_entity.dart';
import '../../domain/repositories/caregiver_repository.dart';
import '../datasources/caregiver_remote_datasource.dart';
import '../models/caregiver_model.dart';

class CaregiverRepositoryImpl implements CaregiverRepository {
  final CaregiverRemoteDataSource _dataSource;
  CaregiverRepositoryImpl(this._dataSource);

  @override
  Future<AppResult<CaregiverEntity>> linkCaregiver(CaregiverEntity caregiver) async {
    try {
      final model = _toModel(caregiver);
      final result = await _dataSource.linkCaregiver(model);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al vincular acompañante'));
    }
  }

  @override
  Future<AppResult<CaregiverEntity?>> getCaregiver(String patientId) async {
    try {
      final model = await _dataSource.getCaregiver(patientId);
      return Right(model);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al obtener acompañante'));
    }
  }

  @override
  Future<AppResult<void>> notifyCaregiver({
    required String caregiverPhone,
    required String message,
    required String patientName,
  }) async {
    try {
      await _dataSource.notifyCaregiver(
        caregiverPhone: caregiverPhone,
        message: message,
        patientName: patientName,
      );
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al notificar al acompañante'));
    }
  }

  @override
  Future<AppResult<void>> unlinkCaregiver(String patientId) async {
    try {
      await _dataSource.unlinkCaregiver(patientId);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al desvincular acompañante'));
    }
  }

  CaregiverModel _toModel(CaregiverEntity e) => CaregiverModel(
        id: e.id,
        patientId: e.patientId,
        name: e.name,
        phone: e.phone,
        relationship: e.relationship,
        canReceiveNotifications: e.canReceiveNotifications,
        canViewAppointments: e.canViewAppointments,
        preferredLanguage: e.preferredLanguage,
        email: e.email,
        linkedAt: e.linkedAt,
      );
}
