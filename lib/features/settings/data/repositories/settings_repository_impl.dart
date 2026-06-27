import 'package:dartz/dartz.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/failures/failure.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_datasource.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsDataSource _dataSource;
  SettingsRepositoryImpl(this._dataSource);

  @override
  Future<AppResult<SettingsEntity>> getSettings(String userId) async {
    try {
      final settings = await _dataSource.getSettings(userId);
      return Right(settings);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Right(SettingsEntity(userId: userId));
    }
  }

  @override
  Future<AppResult<SettingsEntity>> updateSettings(SettingsEntity settings) async {
    try {
      final result = await _dataSource.updateSettings(settings);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnexpectedFailure(message: 'Error al guardar configuración'));
    }
  }

  @override
  Stream<SettingsEntity> watchSettings(String userId) =>
      _dataSource.watchSettings(userId);
}
