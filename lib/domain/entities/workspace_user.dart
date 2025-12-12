import 'package:equatable/equatable.dart';

enum WorkspaceRole { owner, admin, member }
enum InvitationStatus { pending, accepted, revoked }

class WorkspaceUser extends Equatable {
  final String id;
  final String workspaceId;
  final String userId;
  final WorkspaceRole rol;
  final InvitationStatus estadoInvitacion;
  final DateTime creadoEn;

  const WorkspaceUser({
    required this.id,
    required this.workspaceId,
    required this.userId,
    required this.rol,
    required this.estadoInvitacion,
    required this.creadoEn,
  });

  @override
  List<Object?> get props => [id, workspaceId, userId, rol, estadoInvitacion, creadoEn];
}
