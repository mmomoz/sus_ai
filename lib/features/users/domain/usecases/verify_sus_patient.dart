import '../../../../shared/models/result.dart';
import '../repositories/user_repository.dart';

class VerifySusPatientParams {
  final String ci;
  final DateTime birthDate;
  const VerifySusPatientParams({required this.ci, required this.birthDate});
}

class VerifySusPatient extends UseCase<bool, VerifySusPatientParams> {
  final UserRepository _repository;
  VerifySusPatient(this._repository);

  @override
  Future<AppResult<bool>> call(VerifySusPatientParams params) =>
      _repository.verifySusPatient(ci: params.ci, birthDate: params.birthDate);
}
