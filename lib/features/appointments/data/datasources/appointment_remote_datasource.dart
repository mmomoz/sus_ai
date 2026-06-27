import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/firestore_constants.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/appointment_model.dart';
import '../../domain/entities/appointment_entity.dart';

abstract class AppointmentRemoteDataSource {
  Future<AppointmentModel> createAppointment(AppointmentModel appointment);
  Future<List<AppointmentModel>> getAppointments(String patientId);
  Future<AppointmentModel> getAppointment(String appointmentId);
  Future<void> cancelAppointment({required String appointmentId, required String reason});
  Future<AppointmentModel> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTime,
  });
  Stream<List<AppointmentModel>> watchPatientAppointments(String patientId);
  Future<List<String>> getAvailableTimeSlots({
    required String healthCenterId,
    required String serviceId,
    required DateTime date,
  });
}

class AppointmentRemoteDataSourceImpl implements AppointmentRemoteDataSource {
  final FirebaseFirestore _db;
  static const _uuid = Uuid();

  AppointmentRemoteDataSourceImpl(this._db);

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestoreConstants.appointments);

  @override
  Future<AppointmentModel> createAppointment(AppointmentModel appointment) async {
    try {
      final id = _uuid.v4();
      final data = appointment.toFirestore();
      data['appointmentId'] = id;
      data['createdAt'] = FieldValue.serverTimestamp();
      await _col.doc(id).set(data);
      AppLogger.firebase('Appointment created: $id');
      final doc = await _col.doc(id).get();
      return AppointmentModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw DatabaseException(message: e.message ?? 'Error al crear cita', code: e.code);
    }
  }

  @override
  Future<List<AppointmentModel>> getAppointments(String patientId) async {
    try {
      final query = await _col
          .where('patientId', isEqualTo: patientId)
          .orderBy('date', descending: true)
          .get();
      return query.docs.map(AppointmentModel.fromFirestore).toList();
    } on FirebaseException catch (e) {
      throw DatabaseException(message: e.message ?? 'Error al obtener citas', code: e.code);
    }
  }

  @override
  Future<AppointmentModel> getAppointment(String appointmentId) async {
    final doc = await _col.doc(appointmentId).get();
    if (!doc.exists) {
      throw const NotFoundException(message: 'Cita no encontrada', code: 'not-found');
    }
    return AppointmentModel.fromFirestore(doc);
  }

  @override
  Future<void> cancelAppointment({
    required String appointmentId,
    required String reason,
  }) async {
    try {
      await _col.doc(appointmentId).update({
        'status': AppointmentStatusEntity.cancelled.name,
        'cancellationReason': reason,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw DatabaseException(message: e.message ?? 'Error al cancelar cita', code: e.code);
    }
  }

  @override
  Future<AppointmentModel> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTime,
  }) async {
    try {
      await _col.doc(appointmentId).update({
        'date': Timestamp.fromDate(newDate),
        'time': newTime,
        'status': AppointmentStatusEntity.rescheduled.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return getAppointment(appointmentId);
    } on FirebaseException catch (e) {
      throw DatabaseException(message: e.message ?? 'Error al reagendar cita', code: e.code);
    }
  }

  @override
  Stream<List<AppointmentModel>> watchPatientAppointments(String patientId) {
    return _col
        .where('patientId', isEqualTo: patientId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((s) => s.docs.map(AppointmentModel.fromFirestore).toList());
  }

  @override
  Future<List<String>> getAvailableTimeSlots({
    required String healthCenterId,
    required String serviceId,
    required DateTime date,
  }) async {
    // TODO: query a Cloud Function that checks real-time slot availability
    // For now, return all standard slots minus already-booked ones
    const allSlots = [
      '08:00', '08:30', '09:00', '09:30', '10:00', '10:30',
      '11:00', '11:30', '14:00', '14:30', '15:00', '15:30',
    ];
    final booked = await _col
        .where('healthCenterId', isEqualTo: healthCenterId)
        .where('date', isEqualTo: Timestamp.fromDate(date))
        .where('status', whereIn: ['confirmed', 'pending'])
        .get();
    final bookedTimes = booked.docs.map((d) => d['time'] as String).toSet();
    return allSlots.where((t) => !bookedTimes.contains(t)).toList();
  }
}
