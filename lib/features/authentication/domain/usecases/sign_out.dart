import '../../../../shared/models/result.dart';
import '../repositories/auth_repository.dart';

class SignOut extends UseCase<void, NoParams> {
  final AuthRepository _repository;

  SignOut(this._repository);

  @override
  Future<AppResult<void>> call(NoParams params) => _repository.signOut();
}
