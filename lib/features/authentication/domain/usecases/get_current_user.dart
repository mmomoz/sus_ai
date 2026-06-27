import '../../../../shared/models/result.dart';
import '../entities/auth_user_entity.dart';
import '../repositories/auth_repository.dart';

class GetCurrentUser extends UseCase<AuthUserEntity?, NoParams> {
  final AuthRepository _repository;

  GetCurrentUser(this._repository);

  @override
  Future<AppResult<AuthUserEntity?>> call(NoParams params) async =>
      success(_repository.currentUser);

  Stream<AuthUserEntity?> stream() => _repository.authStateChanges;
}
