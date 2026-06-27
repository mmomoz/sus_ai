import '../../../../shared/models/result.dart';
import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';

class GetUserProfile extends UseCase<UserEntity, String> {
  final UserRepository _repository;
  GetUserProfile(this._repository);

  @override
  Future<AppResult<UserEntity>> call(String uid) =>
      _repository.getUserProfile(uid);
}
