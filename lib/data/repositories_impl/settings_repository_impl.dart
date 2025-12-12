import '../../domain/entities/user_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/local/database_helper.dart';
import '../models/user_settings_model.dart';
import 'package:uuid/uuid.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final DatabaseHelper _dbHelper;

  SettingsRepositoryImpl([DatabaseHelper? dbHelper]) : _dbHelper = dbHelper ?? DatabaseHelper();

  @override
  Future<UserSettings> getSettings(String userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'user_settings',
      where: 'user_id = ?',
      whereArgs: [userId],
    );

    if (maps.isNotEmpty) {
      return UserSettingsModel.fromJson(maps.first);
    } else {
      // Create default settings if not exists
      final newSettings = UserSettings(
        id: const Uuid().v4(),
        userId: userId,
        tema: ThemePreference.system,
        formatoHora24: true,
        zonaHoraria: 'UTC',
      );
      final model = UserSettingsModel.fromEntity(newSettings);
      await db.insert('user_settings', model.toJson());
      return newSettings;
    }
  }

  @override
  Future<void> updateSettings(UserSettings settings) async {
    final db = await _dbHelper.database;
    final model = UserSettingsModel.fromEntity(settings);
    await db.update(
      'user_settings',
      model.toJson(),
      where: 'id = ?',
      whereArgs: [settings.id],
    );
  }
}
