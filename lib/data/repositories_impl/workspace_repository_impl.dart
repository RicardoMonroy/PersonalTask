import 'package:sqflite/sqflite.dart';
import '../../domain/entities/workspace.dart';
import '../../domain/entities/workspace_user.dart';
import '../../domain/repositories/workspace_repository.dart';
import '../datasources/local/database_helper.dart';
import '../models/workspace_model.dart';
import '../models/workspace_user_model.dart';

class WorkspaceRepositoryImpl implements WorkspaceRepository {
  final DatabaseHelper _dbHelper;

  WorkspaceRepositoryImpl([DatabaseHelper? dbHelper]) : _dbHelper = dbHelper ?? DatabaseHelper();

  @override
  Future<List<Workspace>> getWorkspacesForUser(String userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT w.* FROM workspaces w
      INNER JOIN workspace_users wu ON w.id = wu.workspace_id
      WHERE wu.user_id = ?
    ''', [userId]);

    return List.generate(maps.length, (i) => WorkspaceModel.fromJson(maps[i]));
  }

  @override
  Future<Workspace?> getWorkspaceById(String workspaceId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'workspaces',
      where: 'id = ?',
      whereArgs: [workspaceId],
    );
    if (maps.isEmpty) return null;
    return WorkspaceModel.fromJson(maps.first);
  }

  @override
  Future<Workspace> createWorkspace(Workspace workspace) async {
    final db = await _dbHelper.database;
    final model = WorkspaceModel.fromEntity(workspace);
    await db.insert(
      'workspaces',
      model.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return workspace;
  }

  @override
  Future<void> updateWorkspace(Workspace workspace) async {
    final db = await _dbHelper.database;
    final model = WorkspaceModel.fromEntity(workspace);
    await db.update(
      'workspaces',
      model.toJson(),
      where: 'id = ?',
      whereArgs: [workspace.id],
    );
  }

  @override
  Future<void> deleteWorkspace(String workspaceId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'workspaces',
      where: 'id = ?',
      whereArgs: [workspaceId],
    );
  }
  
  @override
  Future<List<WorkspaceUser>> getWorkspaceMembers(String workspaceId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'workspace_users',
      where: 'workspace_id = ?',
      whereArgs: [workspaceId],
    );
    return List.generate(maps.length, (i) => WorkspaceUserModel.fromJson(maps[i]));
  }

  @override
  Future<void> inviteUserToWorkspace(String workspaceId, String email, WorkspaceRole role) async {
    // TODO: Implement invitation logic (requires finding user by email first)
  }
}
