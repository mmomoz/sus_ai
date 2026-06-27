import 'package:dartz/dartz.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/ai_response_entity.dart';
import '../../domain/repositories/ai_repository.dart';
import '../datasources/gemini_datasource.dart';

class AiRepositoryImpl implements AiRepository {
  final GeminiDataSource _dataSource;
  AiRepositoryImpl(this._dataSource);

  @override
  Future<AppResult<SymptomAnalysisEntity>> interpretSymptoms(
    String transcript, {
    String language = 'es',
  }) async {
    try {
      final result = await _dataSource.interpretSymptoms(transcript, language: language);
      return Right(result);
    } on GeminiException catch (e) {
      AppLogger.e('interpretSymptoms failed', e);
      return Left(GeminiFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al interpretar síntomas'));
    }
  }

  @override
  Future<AppResult<EmergencyAnalysisEntity>> detectEmergency(String transcript) async {
    try {
      final result = await _dataSource.detectEmergency(transcript);
      return Right(result);
    } on GeminiException catch (e) {
      return Left(GeminiFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al detectar emergencia'));
    }
  }

  @override
  Future<AppResult<Map<String, dynamic>>> recommendService({
    required String symptoms,
    required String municipality,
    required bool isAdultMayor,
    List<String> availableServices = const [],
  }) async {
    try {
      final result = await _dataSource.recommendService(
        symptoms: symptoms,
        municipality: municipality,
        isAdultMayor: isAdultMayor,
        availableServices: availableServices,
      );
      return Right(result);
    } on GeminiException catch (e) {
      return Left(GeminiFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al recomendar servicio'));
    }
  }

  @override
  Future<AppResult<GenUIConfigEntity>> generateGenUIConfig({
    required int age,
    required bool hasVisionAccessibility,
    required bool hasHearingAccessibility,
    required bool hasWheelchairAccessibility,
    required bool isAdultMayor,
    String? voiceTranscript,
  }) async {
    try {
      final result = await _dataSource.generateGenUIConfig(
        age: age,
        hasVisionAccessibility: hasVisionAccessibility,
        hasHearingAccessibility: hasHearingAccessibility,
        hasWheelchairAccessibility: hasWheelchairAccessibility,
        isAdultMayor: isAdultMayor,
        voiceTranscript: voiceTranscript,
      );
      return Right(result);
    } on GeminiException catch (e) {
      return Left(GeminiFailure(message: e.message, code: e.code));
    } catch (e) {
      // Fallback to safe defaults so the app never crashes on GenUI failure
      return Right(GenUIConfigEntity.defaults());
    }
  }

  @override
  Future<AppResult<String>> simplifyText(String medicalText) async {
    try {
      final result = await _dataSource.simplifyText(medicalText);
      return Right(result);
    } on GeminiException catch (e) {
      return Left(GeminiFailure(message: e.message, code: e.code));
    } catch (e) {
      return Right(medicalText);
    }
  }

  @override
  Future<AppResult<Map<String, dynamic>>> summarizeAppointment({
    required String centerName,
    required String service,
    required String date,
    required String time,
    required String address,
    required String patientName,
  }) async {
    try {
      final result = await _dataSource.summarizeAppointment(
        centerName: centerName,
        service: service,
        date: date,
        time: time,
        address: address,
        patientName: patientName,
      );
      return Right(result);
    } on GeminiException catch (e) {
      return Left(GeminiFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al resumir la cita'));
    }
  }

  @override
  Future<AppResult<String>> explainTerm(String term) async {
    try {
      final result = await _dataSource.explainTerm(term);
      return Right(result);
    } on GeminiException catch (e) {
      return Left(GeminiFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al explicar el término'));
    }
  }
}
