import '../../../../shared/models/result.dart';
import '../entities/settings_entity.dart';
import '../repositories/settings_repository.dart';

class GetSettings extends UseCase<SettingsEntity, String> {
  final SettingsRepository _repository;
  GetSettings(this._repository);

  @override
  Future<AppResult<SettingsEntity>> call(String userId) =>
      _repository.getSettings(userId);
}
