import '../../../../shared/models/result.dart';
import '../entities/auth_user_entity.dart';
import '../repositories/auth_repository.dart';

class SignInAnonymously extends UseCase<AuthUserEntity, NoParams> {
  final AuthRepository _repository;

  SignInAnonymously(this._repository);

  @override
  Future<AppResult<AuthUserEntity>> call(NoParams params) =>
      _repository.signInAnonymously();
}
