import '../../../../shared/models/result.dart';
import '../entities/caregiver_entity.dart';

abstract class CaregiverRepository {
  Future<AppResult<CaregiverEntity>> linkCaregiver(CaregiverEntity caregiver);
  Future<AppResult<CaregiverEntity?>> getCaregiver(String patientId);
  Future<AppResult<void>> notifyCaregiver({
    required String caregiverPhone,
    required String message,
    required String patientName,
  });
  Future<AppResult<void>> unlinkCaregiver(String patientId);
}
