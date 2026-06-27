import '../../../../shared/models/result.dart';
import '../entities/caregiver_entity.dart';
import '../repositories/caregiver_repository.dart';

class LinkCaregiver extends UseCase<CaregiverEntity, CaregiverEntity> {
  final CaregiverRepository _repository;
  LinkCaregiver(this._repository);

  @override
  Future<AppResult<CaregiverEntity>> call(CaregiverEntity caregiver) =>
      _repository.linkCaregiver(caregiver);
}
