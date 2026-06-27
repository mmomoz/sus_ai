import 'package:dartz/dartz.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/appointment_entity.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../datasources/appointment_remote_datasource.dart';
import '../models/appointment_model.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  final AppointmentRemoteDataSource _dataSource;
  AppointmentRepositoryImpl(this._dataSource);

  @override
  Future<AppResult<AppointmentEntity>> createAppointment(AppointmentEntity a) async {
    try {
      final model = _toModel(a);
      final result = await _dataSource.createAppointment(model);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      AppLogger.e('createAppointment error', e);
      return Left(UnexpectedFailure(message: 'Error al crear la cita'));
    }
  }

  @override
  Future<AppResult<List<AppointmentEntity>>> getAppointments(String patientId) async {
    try {
      final models = await _dataSource.getAppointments(patientId);
      return Right(models);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al obtener las citas'));
    }
  }

  @override
  Future<AppResult<AppointmentEntity>> getAppointment(String id) async {
    try {
      final model = await _dataSource.getAppointment(id);
      return Right(model);
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(message: e.message, code: e.code));
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al obtener la cita'));
    }
  }

  @override
  Future<AppResult<void>> cancelAppointment({
    required String appointmentId,
    required String reason,
  }) async {
    try {
      await _dataSource.cancelAppointment(
        appointmentId: appointmentId,
        reason: reason,
      );
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al cancelar la cita'));
    }
  }

  @override
  Future<AppResult<AppointmentEntity>> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTime,
  }) async {
    try {
      final model = await _dataSource.rescheduleAppointment(
        appointmentId: appointmentId,
        newDate: newDate,
        newTime: newTime,
      );
      return Right(model);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al reagendar la cita'));
    }
  }

  @override
  Stream<List<AppointmentEntity>> watchPatientAppointments(String patientId) =>
      _dataSource.watchPatientAppointments(patientId);

  @override
  Future<AppResult<List<String>>> getAvailableTimeSlots({
    required String healthCenterId,
    required String serviceId,
    required DateTime date,
  }) async {
    try {
      final slots = await _dataSource.getAvailableTimeSlots(
        healthCenterId: healthCenterId,
        serviceId: serviceId,
        date: date,
      );
      return Right(slots);
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al obtener horarios disponibles'));
    }
  }

  AppointmentModel _toModel(AppointmentEntity e) => AppointmentModel(
        appointmentId: e.appointmentId,
        patientId: e.patientId,
        healthCenterId: e.healthCenterId,
        serviceId: e.serviceId,
        doctorId: e.doctorId,
        date: e.date,
        time: e.time,
        status: e.status,
        priority: e.priority,
        symptomSummary: e.symptomSummary,
        generatedByAI: e.generatedByAI,
        qrCode: e.qrCode,
        patientName: e.patientName,
        centerName: e.centerName,
        serviceName: e.serviceName,
        centerPhone: e.centerPhone,
        address: e.address,
        createdAt: e.createdAt,
        updatedAt: e.updatedAt,
      );
}
