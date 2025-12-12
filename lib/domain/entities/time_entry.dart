import 'package:equatable/equatable.dart';

class TimeEntry extends Equatable {
  final String id;
  final String workspaceId;
  final String tareaId;
  final String userId;
  final DateTime inicio;
  final DateTime? fin;
  final int? duracionSegundos;
  final String? nota;
  final DateTime creadoEn;
  final DateTime actualizadoEn;

  const TimeEntry({
    required this.id,
    required this.workspaceId,
    required this.tareaId,
    required this.userId,
    required this.inicio,
    this.fin,
    this.duracionSegundos,
    this.nota,
    required this.creadoEn,
    required this.actualizadoEn,
  });

  @override
  List<Object?> get props => [
        id,
        workspaceId,
        tareaId,
        userId,
        inicio,
        fin,
        duracionSegundos,
        nota,
        creadoEn,
        actualizadoEn,
      ];
}
