import '../../domain/entities/workspace_user.dart';

class WorkspaceUserModel extends WorkspaceUser {
  const WorkspaceUserModel({
    required super.id,
    required super.workspaceId,
    required super.userId,
    required super.rol,
    required super.estadoInvitacion,
    required super.creadoEn,
  });

  factory WorkspaceUserModel.fromEntity(WorkspaceUser user) {
    return WorkspaceUserModel(
      id: user.id,
      workspaceId: user.workspaceId,
      userId: user.userId,
      rol: user.rol,
      estadoInvitacion: user.estadoInvitacion,
      creadoEn: user.creadoEn,
    );
  }

  factory WorkspaceUserModel.fromJson(Map<String, dynamic> json) {
    return WorkspaceUserModel(
      id: json['id'],
      workspaceId: json['workspace_id'],
      userId: json['user_id'],
      rol: WorkspaceRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => WorkspaceRole.member,
      ),
      estadoInvitacion: InvitationStatus.values.firstWhere(
        (e) => e.name == json['invitation_status'], // Fixed typo match db
        orElse: () => InvitationStatus.accepted,
      ),
      creadoEn: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workspace_id': workspaceId,
      'user_id': userId,
      'role': rol.name,
      'invitation_status': estadoInvitacion.name,
      'created_at': creadoEn.toIso8601String(),
    };
  }
}
