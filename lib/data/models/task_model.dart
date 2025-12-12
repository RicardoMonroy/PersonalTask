import '../../domain/entities/task.dart';

class TaskModel extends Task {
  const TaskModel({
    required super.id,
    required super.workspaceId,
    required super.pilarId,
    required super.titulo,
    super.descripcion,
    required super.estado,
    required super.prioridad,
    required super.creadoEn,
    required super.actualizadoEn,
    super.fechaVencimiento,
    super.archivada,
  });

  factory TaskModel.fromEntity(Task task) {
    return TaskModel(
      id: task.id,
      workspaceId: task.workspaceId,
      pilarId: task.pilarId,
      titulo: task.titulo,
      descripcion: task.descripcion,
      estado: task.estado,
      prioridad: task.prioridad,
      creadoEn: task.creadoEn,
      actualizadoEn: task.actualizadoEn,
      fechaVencimiento: task.fechaVencimiento,
      archivada: task.archivada,
    );
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'],
      workspaceId: json['workspace_id'],
      pilarId: json['pillar_id'],
      titulo: json['title'],
      descripcion: json['description'],
      estado: TaskStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TaskStatus.pending,
      ),
      prioridad: TaskPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => TaskPriority.medium,
      ),
      creadoEn: DateTime.parse(json['created_at']),
      actualizadoEn: DateTime.parse(json['updated_at']),
      fechaVencimiento: json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      archivada: json['is_archived'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workspace_id': workspaceId,
      'pillar_id': pilarId,
      'title': titulo,
      'description': descripcion,
      'status': estado.name,
      'priority': prioridad.name,
      'created_at': creadoEn.toIso8601String(),
      'updated_at': actualizadoEn.toIso8601String(),
      'due_date': fechaVencimiento?.toIso8601String(),
      'is_archived': archivada ? 1 : 0,
    };
  }
}
