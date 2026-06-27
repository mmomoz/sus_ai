import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/appointment_entity.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../../domain/usecases/cancel_appointment.dart';
import '../../domain/usecases/create_appointment.dart';
import '../../domain/usecases/reschedule_appointment.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';

// Live stream of patient appointments
final appointmentsStreamProvider =
    StreamProvider.autoDispose<List<AppointmentEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();
  return sl<AppointmentRepository>().watchPatientAppointments(user.uid);
});

// Upcoming appointments derived from stream
final upcomingAppointmentsProvider =
    Provider.autoDispose<List<AppointmentEntity>>((ref) {
  return ref.watch(appointmentsStreamProvider).maybeWhen(
        data: (list) => list.where((a) => a.isUpcoming).toList(),
        orElse: () => [],
      );
});

// Past appointments
final pastAppointmentsProvider =
    Provider.autoDispose<List<AppointmentEntity>>((ref) {
  return ref.watch(appointmentsStreamProvider).maybeWhen(
        data: (list) => list.where((a) => !a.isUpcoming).toList(),
        orElse: () => [],
      );
});

// Available time slots for booking
final availableTimeSlotsProvider =
    FutureProvider.autoDispose.family<List<String>, AvailableSlotsParams>(
  (ref, params) async {
    final result = await sl<AppointmentRepository>().getAvailableTimeSlots(
      healthCenterId: params.healthCenterId,
      serviceId: params.serviceId,
      date: params.date,
    );
    return result.fold((_) => [], (slots) => slots);
  },
);

class AvailableSlotsParams {
  final String healthCenterId;
  final String serviceId;
  final DateTime date;
  const AvailableSlotsParams({
    required this.healthCenterId,
    required this.serviceId,
    required this.date,
  });
}

// Appointment mutation notifier
final appointmentActionsProvider =
    StateNotifierProvider.autoDispose<AppointmentActionsNotifier, AppointmentActionsState>(
  (ref) => AppointmentActionsNotifier(ref),
);

class AppointmentActionsState {
  final bool isLoading;
  final String? error;
  final AppointmentEntity? lastCreated;

  const AppointmentActionsState({
    this.isLoading = false,
    this.error,
    this.lastCreated,
  });

  AppointmentActionsState copyWith({
    bool? isLoading,
    String? error,
    AppointmentEntity? lastCreated,
  }) =>
      AppointmentActionsState(
        isLoading: isLoading ?? this.isLoading,
        error: error,
        lastCreated: lastCreated ?? this.lastCreated,
      );
}

class AppointmentActionsNotifier extends StateNotifier<AppointmentActionsState> {
  final Ref _ref;
  AppointmentActionsNotifier(this._ref) : super(const AppointmentActionsState());

  Future<AppointmentEntity?> createAppointment(AppointmentEntity appointment) async {
    state = state.copyWith(isLoading: true);
    final result = await sl<CreateAppointment>().call(appointment);
    return result.fold(
      (f) {
        state = state.copyWith(isLoading: false, error: f.message);
        return null;
      },
      (created) {
        state = state.copyWith(isLoading: false, lastCreated: created);
        _ref.invalidate(appointmentsStreamProvider);
        return created;
      },
    );
  }

  Future<bool> cancelAppointment(String id, String reason) async {
    state = state.copyWith(isLoading: true);
    final result = await sl<CancelAppointment>().call(
      CancelAppointmentParams(appointmentId: id, reason: reason),
    );
    return result.fold(
      (f) {
        state = state.copyWith(isLoading: false, error: f.message);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  Future<AppointmentEntity?> rescheduleAppointment(
    String id,
    DateTime newDate,
    String newTime,
  ) async {
    state = state.copyWith(isLoading: true);
    final result = await sl<RescheduleAppointment>().call(
      RescheduleAppointmentParams(
        appointmentId: id,
        newDate: newDate,
        newTime: newTime,
      ),
    );
    return result.fold(
      (f) {
        state = state.copyWith(isLoading: false, error: f.message);
        return null;
      },
      (updated) {
        state = state.copyWith(isLoading: false);
        return updated;
      },
    );
  }
}
