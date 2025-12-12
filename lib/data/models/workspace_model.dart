import '../../domain/entities/workspace.dart';

class WorkspaceModel extends Workspace {
  const WorkspaceModel({
    required super.id,
    required super.nombre,
    required super.tipo,
    required super.propietarioId,
    required super.planId,
    required super.creadoEn,
    required super.actualizadoEn,
  });

  factory WorkspaceModel.fromEntity(Workspace workspace) {
    return WorkspaceModel(
      id: workspace.id,
      nombre: workspace.nombre,
      tipo: workspace.tipo,
      propietarioId: workspace.propietarioId,
      planId: workspace.planId,
      creadoEn: workspace.creadoEn,
      actualizadoEn: workspace.actualizadoEn,
    );
  }

  factory WorkspaceModel.fromJson(Map<String, dynamic> json) {
    return WorkspaceModel(
      id: json['id'],
      nombre: json['name'],
      tipo: WorkspaceType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => WorkspaceType.personal,
      ),
      propietarioId: json['owner_id'],
      planId: json['plan_id'],
      creadoEn: DateTime.parse(json['created_at']),
      actualizadoEn: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': nombre,
      'type': tipo.name,
      'owner_id': propietarioId,
      'plan_id': planId,
      'created_at': creadoEn.toIso8601String(),
      'updated_at': actualizadoEn.toIso8601String(),
    };
  }
}
