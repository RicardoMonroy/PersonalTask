import '../../domain/entities/time_entry.dart';

class TimeEntryModel extends TimeEntry {
  const TimeEntryModel({
    required super.id,
    required super.workspaceId,
    required super.tareaId,
    required super.userId,
    required super.inicio,
    super.fin,
    super.duracionSegundos,
    super.nota,
    required super.creadoEn,
    required super.actualizadoEn,
  });

  factory TimeEntryModel.fromEntity(TimeEntry entry) {
    return TimeEntryModel(
      id: entry.id,
      workspaceId: entry.workspaceId,
      tareaId: entry.tareaId,
      userId: entry.userId,
      inicio: entry.inicio,
      fin: entry.fin,
      duracionSegundos: entry.duracionSegundos,
      nota: entry.nota,
      creadoEn: entry.creadoEn,
      actualizadoEn: entry.actualizadoEn,
    );
  }

  factory TimeEntryModel.fromJson(Map<String, dynamic> json) {
    return TimeEntryModel(
      id: json['id'],
      workspaceId: json['workspace_id'],
      tareaId: json['task_id'],
      userId: json['user_id'],
      inicio: DateTime.parse(json['started_at']),
      fin: json['ended_at'] != null ? DateTime.parse(json['ended_at']) : null,
      duracionSegundos: json['duration_seconds'],
      nota: json['note'],
      creadoEn: DateTime.parse(json['created_at']),
      actualizadoEn: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workspace_id': workspaceId,
      'task_id': tareaId,
      'user_id': userId,
      'started_at': inicio.toIso8601String(),
      'ended_at': fin?.toIso8601String(),
      'duration_seconds': duracionSegundos,
      'note': nota,
      'created_at': creadoEn.toIso8601String(),
      'updated_at': actualizadoEn.toIso8601String(),
    };
  }
}
