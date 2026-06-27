import '../../../../shared/models/result.dart';
import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';

class CreateUserProfile extends UseCase<UserEntity, UserEntity> {
  final UserRepository _repository;
  CreateUserProfile(this._repository);

  @override
  Future<AppResult<UserEntity>> call(UserEntity user) =>
      _repository.createUserProfile(user);
}
