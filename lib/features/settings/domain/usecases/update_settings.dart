import '../../../../shared/models/result.dart';
import '../entities/settings_entity.dart';
import '../repositories/settings_repository.dart';

class UpdateSettings extends UseCase<SettingsEntity, SettingsEntity> {
  final SettingsRepository _repository;
  UpdateSettings(this._repository);

  @override
  Future<AppResult<SettingsEntity>> call(SettingsEntity settings) =>
      _repository.updateSettings(settings);
}
