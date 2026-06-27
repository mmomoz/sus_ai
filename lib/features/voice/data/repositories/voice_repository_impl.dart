import 'package:dartz/dartz.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/failures/failure.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/voice_request_entity.dart';
import '../../domain/repositories/voice_repository.dart';
import '../datasources/voice_datasource.dart';
import '../models/voice_request_model.dart';

class VoiceRepositoryImpl implements VoiceRepository {
  final VoiceDataSource _dataSource;
  VoiceRepositoryImpl(this._dataSource);

  @override
  Future<AppResult<VoiceRequestEntity>> saveVoiceRequest({
    required String patientId,
    required VoiceRequestEntity request,
  }) async {
    try {
      final model = _toModel(request);
      final result = await _dataSource.saveVoiceRequest(
        patientId: patientId,
        request: model,
      );
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al procesar solicitud de voz'));
    }
  }

  @override
  Future<AppResult<List<VoiceRequestEntity>>> getVoiceHistory(String patientId) async {
    try {
      final models = await _dataSource.getVoiceHistory(patientId);
      return Right(models);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al obtener historial'));
    }
  }

  VoiceRequestModel _toModel(VoiceRequestEntity e) => VoiceRequestModel(
        id: e.id,
        originalTranscript: e.originalTranscript,
        cleanTranscript: e.cleanTranscript,
        geminiInterpretation: e.geminiInterpretation,
        serviceDetected: e.serviceDetected,
        confidence: e.confidence,
        priority: e.priority,
        language: e.language,
        audioUrl: e.audioUrl,
        createdAt: e.createdAt,
      );
}
