import '../../../../shared/models/result.dart';
import '../entities/settings_entity.dart';

abstract class SettingsRepository {
  Future<AppResult<SettingsEntity>> getSettings(String userId);
  Future<AppResult<SettingsEntity>> updateSettings(SettingsEntity settings);
  Stream<SettingsEntity> watchSettings(String userId);
}
