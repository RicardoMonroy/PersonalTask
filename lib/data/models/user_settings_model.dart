import '../../domain/entities/user_settings.dart';

class UserSettingsModel extends UserSettings {
  const UserSettingsModel({
    required super.id,
    required super.userId,
    super.workspaceId,
    required super.tema,
    required super.formatoHora24,
    required super.zonaHoraria,
    super.objetivoMinutosPorDia,
  });

  factory UserSettingsModel.fromEntity(UserSettings settings) {
    return UserSettingsModel(
      id: settings.id,
      userId: settings.userId,
      workspaceId: settings.workspaceId,
      tema: settings.tema,
      formatoHora24: settings.formatoHora24,
      zonaHoraria: settings.zonaHoraria,
      objetivoMinutosPorDia: settings.objetivoMinutosPorDia,
    );
  }

  factory UserSettingsModel.fromJson(Map<String, dynamic> json) {
    return UserSettingsModel(
      id: json['id'],
      userId: json['user_id'],
      workspaceId: json['workspace_id'],
      tema: ThemePreference.values.firstWhere(
        (e) => e.name == json['theme'],
        orElse: () => ThemePreference.system,
      ),
      formatoHora24: json['use_24h_format'] == 1,
      zonaHoraria: json['timezone'] ?? 'UTC',
      objetivoMinutosPorDia: json['daily_goal_minutes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'workspace_id': workspaceId,
      'theme': tema.name,
      'use_24h_format': formatoHora24 ? 1 : 0,
      'timezone': zonaHoraria,
      'daily_goal_minutes': objetivoMinutosPorDia,
    };
  }
}
