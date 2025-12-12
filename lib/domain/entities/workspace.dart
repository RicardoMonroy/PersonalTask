import 'package:equatable/equatable.dart';

enum WorkspaceType { personal, team }

class Workspace extends Equatable {
  final String id;
  final String nombre;
  final WorkspaceType tipo;
  final String propietarioId;
  final String planId;
  final DateTime creadoEn;
  final DateTime actualizadoEn;

  const Workspace({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.propietarioId,
    required this.planId,
    required this.creadoEn,
    required this.actualizadoEn,
  });

  @override
  List<Object?> get props => [id, nombre, tipo, propietarioId, planId, creadoEn, actualizadoEn];
}
