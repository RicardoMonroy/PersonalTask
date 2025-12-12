import '../../domain/entities/plan_limits.dart';

class PlanLimitsModel extends PlanLimits {
  const PlanLimitsModel({
    required super.id,
    required super.planId,
    super.maxPilares,
    super.maxTareasActivas,
    super.maxWorkspacesPorUsuario,
    super.maxMiembrosPorWorkspace,
  });

  factory PlanLimitsModel.fromEntity(PlanLimits limits) {
    return PlanLimitsModel(
      id: limits.id,
      planId: limits.planId,
      maxPilares: limits.maxPilares,
      maxTareasActivas: limits.maxTareasActivas,
      maxWorkspacesPorUsuario: limits.maxWorkspacesPorUsuario,
      maxMiembrosPorWorkspace: limits.maxMiembrosPorWorkspace,
    );
  }

  factory PlanLimitsModel.fromJson(Map<String, dynamic> json) {
    return PlanLimitsModel(
      id: json['id'],
      planId: json['plan_id'],
      maxPilares: json['max_pillars'],
      maxTareasActivas: json['max_active_tasks'],
      maxWorkspacesPorUsuario: json['max_workspaces_per_user'],
      maxMiembrosPorWorkspace: json['max_members_per_workspace'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plan_id': planId,
      'max_pillars': maxPilares,
      'max_active_tasks': maxTareasActivas,
      'max_workspaces_per_user': maxWorkspacesPorUsuario,
      'max_members_per_workspace': maxMiembrosPorWorkspace,
    };
  }
}
