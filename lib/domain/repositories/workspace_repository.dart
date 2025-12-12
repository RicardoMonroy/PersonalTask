import '../entities/workspace.dart';
import '../entities/workspace_user.dart';

abstract class WorkspaceRepository {
  Future<List<Workspace>> getWorkspacesForUser(String userId);
  Future<Workspace?> getWorkspaceById(String workspaceId);
  Future<Workspace> createWorkspace(Workspace workspace);
  Future<void> updateWorkspace(Workspace workspace);
  Future<void> deleteWorkspace(String workspaceId);
  
  Future<List<WorkspaceUser>> getWorkspaceMembers(String workspaceId);
  Future<void> inviteUserToWorkspace(String workspaceId, String email, WorkspaceRole role);
}
