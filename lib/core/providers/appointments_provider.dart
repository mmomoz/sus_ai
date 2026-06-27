import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/appointments/data/models/appointment_model.dart';

final patientAppointmentsProvider =
    StreamProvider.family<List<AppointmentModel>, String>((ref, patientId) {
  return FirebaseFirestore.instance
      .collection('appointments')
      .where('patientId', isEqualTo: patientId)
      .orderBy('date', descending: true)
      .snapshots()
      .map((s) => s.docs.map(AppointmentModel.fromFirestore).toList());
});

final availableSlotsProvider =
    FutureProvider.family<List<String>, _SlotQuery>((ref, query) async {
  const allSlots = [
    '08:00', '08:30', '09:00', '09:30', '10:00', '10:30',
    '11:00', '11:30', '14:00', '14:30', '15:00', '15:30',
  ];
  final date = query.date;
  final start = DateTime(date.year, date.month, date.day);
  final end = start.add(const Duration(days: 1));

  final booked = await FirebaseFirestore.instance
      .collection('appointments')
      .where('healthCenterId', isEqualTo: query.centerId)
      .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
      .where('date', isLessThan: Timestamp.fromDate(end))
      .where('status', whereIn: ['confirmed', 'pending'])
      .get();

  final bookedTimes = booked.docs.map((d) => d['time'] as String).toSet();
  return allSlots.where((t) => !bookedTimes.contains(t)).toList();
});

class _SlotQuery {
  final String centerId;
  final DateTime date;
  const _SlotQuery({required this.centerId, required this.date});

  @override
  bool operator ==(Object other) =>
      other is _SlotQuery &&
      other.centerId == centerId &&
      other.date.year == date.year &&
      other.date.month == date.month &&
      other.date.day == date.day;

  @override
  int get hashCode => Object.hash(centerId, date.year, date.month, date.day);
}

SlotQuery slotQuery({required String centerId, required DateTime date}) =>
    _SlotQuery(centerId: centerId, date: date);

typedef SlotQuery = _SlotQuery;
