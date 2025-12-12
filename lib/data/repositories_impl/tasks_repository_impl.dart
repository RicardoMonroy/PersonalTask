import 'package:sqflite/sqflite.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/pillar.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../datasources/local/database_helper.dart';
import '../models/task_model.dart';
import '../models/pillar_model.dart';
import '../models/task_step_model.dart';
import '../../domain/entities/task_step.dart';

class TasksRepositoryImpl implements TasksRepository {
  final DatabaseHelper _dbHelper;

  TasksRepositoryImpl([DatabaseHelper? dbHelper]) : _dbHelper = dbHelper ?? DatabaseHelper();

  // Pillars
  @override
  Future<List<Pillar>> getPillars(String workspaceId) async {
    final db = await _dbHelper.database;
    // Sort columns by last active time entry.
    // We join active tasks -> time entries.
    // If no time entries, it falls back to null, effectively bottom or sort_order.
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT p.*, MAX(te.updated_at) as last_active
      FROM pillars p
      LEFT JOIN tasks t ON p.id = t.pillar_id
      LEFT JOIN time_entries te ON t.id = te.task_id
      WHERE p.workspace_id = ? AND p.is_active = 1
      GROUP BY p.id
      ORDER BY last_active DESC, p.sort_order ASC
    ''', [workspaceId]);
    
    return List.generate(maps.length, (i) => PillarModel.fromJson(maps[i]));
  }

  @override
  Future<Pillar?> getPillarById(String pillarId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pillars',
      where: 'id = ?',
      whereArgs: [pillarId],
    );
    if (maps.isEmpty) return null;
    return PillarModel.fromJson(maps.first);
  }

  @override
  Future<Pillar> createPillar(Pillar pillar) async {
    final db = await _dbHelper.database;
    final model = PillarModel.fromEntity(pillar);
    await db.insert(
      'pillars',
      model.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return pillar;
  }

  @override
  Future<void> updatePillar(Pillar pillar) async {
    final db = await _dbHelper.database;
    final model = PillarModel.fromEntity(pillar);
    await db.update(
      'pillars',
      model.toJson(),
      where: 'id = ?',
      whereArgs: [pillar.id],
    );
  }

  @override
  Future<void> deletePillar(String pillarId) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      // 1. Get Tasks for this pillar
      final List<Map<String, dynamic>> tasks = await txn.query(
        'tasks',
        columns: ['id'],
        where: 'pillar_id = ?', // Check schema name in getTasks (pillar_id based on query below, but check getTasks)
        whereArgs: [pillarId],
      );
      // Wait, getTasks uses 'pillar_id' in whereClause?
      // "whereClause += ' AND pillar_id = ?';" (Line 94)
      // Yes.
      
      final taskIds = tasks.map((t) => t['id'] as String).toList();
      
      if (taskIds.isNotEmpty) {
        // 2. Delete Time Entries
        // time_entries uses 'task_id' (from Schema)
        /* 
           Batch delete?
           txn.delete('time_entries', where: 'task_id IN (...)')
           Sqflite doesn't support 'IN (?)' with list easily without dynamic placeholders.
        */
        final placeholders = List.filled(taskIds.length, '?').join(',');
        await txn.rawDelete(
          'DELETE FROM time_entries WHERE task_id IN ($placeholders)',
          taskIds
        );

        // 3. Delete Task Steps
        await txn.rawDelete(
          'DELETE FROM task_steps WHERE task_id IN ($placeholders)',
          taskIds
        );
        
        // 4. Delete Tasks
        await txn.delete(
          'tasks',
          where: 'pillar_id = ?',
          whereArgs: [pillarId],
        );
      }

      // 5. Delete Pillar
      await txn.delete(
        'pillars',
        where: 'id = ?',
        whereArgs: [pillarId],
      );
    });
  }

  // Tasks
  @override
  Future<List<Task>> getTasks(String workspaceId, {String? pillarId}) async {
    final db = await _dbHelper.database;
    String whereClause = 'workspace_id = ? AND is_archived = 0';
    List<dynamic> whereArgs = [workspaceId];

    if (pillarId != null) {
      whereClause += ' AND pillar_id = ?';
      whereArgs.add(pillarId);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'created_at DESC', // Or by priority
    );
    return List.generate(maps.length, (i) => TaskModel.fromJson(maps[i]));
  }

  @override
  Future<List<Task>> getRecentTasks(String workspaceId, {int limit = 5}) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT t.* 
      FROM tasks t
      JOIN time_entries te ON t.id = te.task_id
      WHERE te.workspace_id = ?
      GROUP BY t.id
      ORDER BY MAX(te.started_at) DESC
      LIMIT ?
    ''', [workspaceId, limit]);

    return List.generate(maps.length, (i) => TaskModel.fromJson(maps[i]));
  }

  @override
  Future<Task?> getTaskById(String taskId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [taskId],
    );
    if (maps.isEmpty) return null;
    return TaskModel.fromJson(maps.first);
  }

  @override
  Future<Task> createTask(Task task) async {
    final db = await _dbHelper.database;
    final model = TaskModel.fromEntity(task);
    await db.insert(
      'tasks',
      model.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return task;
  }

  @override
  Future<void> updateTask(Task task) async {
    final db = await _dbHelper.database;
    final model = TaskModel.fromEntity(task);
    await db.update(
      'tasks',
      model.toJson(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  @override
  Future<void> deleteTask(String taskId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }

  // Steps
  @override
  Future<List<TaskStep>> getSteps(String taskId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'task_steps',
      where: 'task_id = ?',
      whereArgs: [taskId],
      orderBy: 'created_at ASC',
    );
    return List.generate(maps.length, (i) => TaskStepModel.fromJson(maps[i]));
  }

  @override
  Future<void> createStep(TaskStep step) async {
    final db = await _dbHelper.database;
    final model = TaskStepModel.fromEntity(step);
    await db.insert(
      'task_steps',
      model.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateStep(TaskStep step) async {
    final db = await _dbHelper.database;
    final model = TaskStepModel.fromEntity(step);
    await db.update(
      'task_steps',
      model.toJson(),
      where: 'id = ?',
      whereArgs: [step.id],
    );
  }

  @override
  Future<void> deleteStep(String stepId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'task_steps',
      where: 'id = ?',
      whereArgs: [stepId],
    );
  }
}
