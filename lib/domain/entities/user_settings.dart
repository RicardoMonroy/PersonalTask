import 'package:equatable/equatable.dart';

enum ThemePreference { light, dark, system }

class UserSettings extends Equatable {
  final String id;
  final String userId;
  final String? workspaceId;
  final ThemePreference tema;
  final bool formatoHora24;
  final String zonaHoraria;
  final int? objetivoMinutosPorDia;

  const UserSettings({
    required this.id,
    required this.userId,
    this.workspaceId,
    required this.tema,
    required this.formatoHora24,
    required this.zonaHoraria,
    this.objetivoMinutosPorDia,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        workspaceId,
        tema,
        formatoHora24,
        zonaHoraria,
        objetivoMinutosPorDia,
      ];
}
