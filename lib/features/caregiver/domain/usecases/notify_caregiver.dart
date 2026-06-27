import '../../../../shared/models/result.dart';
import '../repositories/caregiver_repository.dart';

class NotifyCaregiverParams {
  final String caregiverPhone;
  final String message;
  final String patientName;

  const NotifyCaregiverParams({
    required this.caregiverPhone,
    required this.message,
    required this.patientName,
  });
}

class NotifyCaregiver extends UseCase<void, NotifyCaregiverParams> {
  final CaregiverRepository _repository;
  NotifyCaregiver(this._repository);

  @override
  Future<AppResult<void>> call(NotifyCaregiverParams params) =>
      _repository.notifyCaregiver(
        caregiverPhone: params.caregiverPhone,
        message: params.message,
        patientName: params.patientName,
      );
}
