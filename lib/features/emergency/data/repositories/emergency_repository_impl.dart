import 'package:dartz/dartz.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/failures/failure.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/emergency_event_entity.dart';
import '../../domain/repositories/emergency_repository.dart';
import '../datasources/emergency_remote_datasource.dart';
import '../models/emergency_event_model.dart';

class EmergencyRepositoryImpl implements EmergencyRepository {
  final EmergencyRemoteDataSource _dataSource;
  EmergencyRepositoryImpl(this._dataSource);

  @override
  Future<AppResult<EmergencyEventEntity>> createEmergencyEvent(
      EmergencyEventEntity event) async {
    try {
      final model = _toModel(event);
      final result = await _dataSource.createEmergencyEvent(model);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al registrar la emergencia'));
    }
  }

  @override
  Future<AppResult<List<EmergencyEventEntity>>> getEmergencyHistory(
      String patientId) async {
    try {
      final models = await _dataSource.getEmergencyHistory(patientId);
      return Right(models);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al obtener historial'));
    }
  }

  EmergencyEventModel _toModel(EmergencyEventEntity e) => EmergencyEventModel(
        id: e.id,
        patientId: e.patientId,
        symptoms: e.symptoms,
        riskLevel: e.riskLevel,
        recommendedAction: e.recommendedAction,
        hospitalSuggested: e.hospitalSuggested,
        latitude: e.latitude,
        longitude: e.longitude,
        timestamp: e.timestamp,
        calledEmergency: e.calledEmergency,
        geminiAnalysis: e.geminiAnalysis,
      );
}
