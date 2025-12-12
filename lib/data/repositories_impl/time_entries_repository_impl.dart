import 'package:sqflite/sqflite.dart';
import '../../domain/entities/time_entry.dart';
import '../../domain/repositories/time_entries_repository.dart';
import '../datasources/local/database_helper.dart';
import '../models/time_entry_model.dart';

class TimeEntriesRepositoryImpl implements TimeEntriesRepository {
  final DatabaseHelper _dbHelper;

  TimeEntriesRepositoryImpl([DatabaseHelper? dbHelper]) : _dbHelper = dbHelper ?? DatabaseHelper();

  @override
  Future<List<TimeEntry>> getTimeEntries(String workspaceId, {
    String? taskId,
    DateTime? start,
    DateTime? end,
  }) async {
    final db = await _dbHelper.database;
    String whereClause = 'workspace_id = ?';
    List<dynamic> whereArgs = [workspaceId];

    if (taskId != null) {
      whereClause += ' AND task_id = ?';
      whereArgs.add(taskId);
    }
    if (start != null) {
      whereClause += ' AND started_at >= ?';
      whereArgs.add(start.toIso8601String());
    }
    if (end != null) {
      whereClause += ' AND started_at <= ?';
      whereArgs.add(end.toIso8601String());
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'time_entries',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'started_at DESC',
    );
    return List.generate(maps.length, (i) => TimeEntryModel.fromJson(maps[i]));
  }

  @override
  Future<int> getTotalDurationForTask(String taskId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT SUM(duration_seconds) as total FROM time_entries WHERE task_id = ? AND duration_seconds IS NOT NULL',
      [taskId]
    );
    if (result.isNotEmpty && result.first['total'] != null) {
      return result.first['total'] as int;
    }
    return 0;
  }

  @override
  Future<TimeEntry> createTimeEntry(TimeEntry entry) async {
    final db = await _dbHelper.database;
    final model = TimeEntryModel.fromEntity(entry);
    await db.insert(
      'time_entries',
      model.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return entry;
  }

  @override
  Future<void> updateTimeEntry(TimeEntry entry) async {
    final db = await _dbHelper.database;
    final model = TimeEntryModel.fromEntity(entry);
    await db.update(
      'time_entries',
      model.toJson(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  @override
  Future<void> deleteTimeEntry(String entryId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'time_entries',
      where: 'id = ?',
      whereArgs: [entryId],
    );
  }

  @override
  Future<TimeEntry?> getActiveTimer(String userId) async {
    final db = await _dbHelper.database;
    // Un timer activo es aquel que ended_at es NULL
    final List<Map<String, dynamic>> maps = await db.query(
      'time_entries',
      where: 'user_id = ? AND ended_at IS NULL',
      whereArgs: [userId],
    );
    if (maps.isEmpty) return null;
    return TimeEntryModel.fromJson(maps.first);
  }

  @override
  Future<void> stopActiveTimer(String userId, DateTime endTime) async {
    final db = await _dbHelper.database;
    // Buscar activo
    final List<Map<String, dynamic>> maps = await db.query(
      'time_entries',
      where: 'user_id = ? AND ended_at IS NULL',
      whereArgs: [userId],
    );
    
    if (maps.isNotEmpty) {
      final activeEntry = TimeEntryModel.fromJson(maps.first);
      final duration = endTime.difference(activeEntry.inicio).inSeconds;
      
      await db.update(
        'time_entries',
        {
          'ended_at': endTime.toIso8601String(),
          'duration_seconds': duration,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [activeEntry.id],
      );
    }
  }
  @override
  Future<void> deleteTimeEntriesForPillar(String pillarId) async {
    final db = await _dbHelper.database;
    // Delete all time entries where the associated task belongs to the given pillar
    await db.rawDelete(
      'DELETE FROM time_entries WHERE task_id IN (SELECT id FROM tasks WHERE pilar_id = ?)',
      [pillarId]
    );
  }
  @override
  Future<Map<String, double>> getDurationByPillar(String workspaceId, {DateTime? start, DateTime? end}) async {
    final db = await _dbHelper.database;
    
    String whereClause = 'te.workspace_id = ? AND te.duration_seconds IS NOT NULL';
    List<dynamic> args = [workspaceId];

    if (start != null) {
      whereClause += ' AND te.started_at >= ?';
      args.add(start.toIso8601String());
    }
    if (end != null) {
      whereClause += ' AND te.started_at <= ?';
      args.add(end.toIso8601String());
    }

    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT t.pillar_id, SUM(te.duration_seconds) as total_seconds
      FROM time_entries te
      JOIN tasks t ON te.task_id = t.id
      WHERE $whereClause
      GROUP BY t.pillar_id
    ''', args);

    final Map<String, double> map = {};
    for (var row in result) {
      if (row['pillar_id'] != null && row['total_seconds'] != null) {
        map[row['pillar_id'] as String] = (row['total_seconds'] as int).toDouble();
      }
    }
    return map;
  }

  @override
  Future<Map<DateTime, double>> getDailyDuration(String workspaceId, DateTime start, DateTime end) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT date(started_at) as day, SUM(duration_seconds) as total_seconds
      FROM time_entries
      WHERE workspace_id = ? 
        AND started_at >= ?
        AND started_at <= ?
        AND duration_seconds IS NOT NULL
      GROUP BY day
    ''', [workspaceId, start.toIso8601String(), end.toIso8601String()]);

    final Map<DateTime, double> map = {};
    for (var row in result) {
      if (row['day'] != null && row['total_seconds'] != null) {
         final dayStr = row['day'] as String; // YYYY-MM-DD
         final date = DateTime.parse(dayStr);
         map[date] = (row['total_seconds'] as int).toDouble();
      }
    }
    return map;
  }

  @override
  Future<List<Map<String, dynamic>>> getTaskDurations(String workspaceId, {DateTime? start, DateTime? end}) async {
    final db = await _dbHelper.database;
    
    String whereClause = 'te.workspace_id = ? AND te.duration_seconds IS NOT NULL';
    List<dynamic> args = [workspaceId];

    if (start != null) {
      whereClause += ' AND te.started_at >= ?';
      args.add(start.toIso8601String());
    }
    if (end != null) {
      whereClause += ' AND te.started_at <= ?';
      args.add(end.toIso8601String());
    }
    
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT t.title as task_title, p.name as pillar_name, p.color_hex as pillar_color, SUM(te.duration_seconds) as total_seconds
      FROM time_entries te
      JOIN tasks t ON te.task_id = t.id
      JOIN pillars p ON t.pillar_id = p.id
      WHERE $whereClause
      GROUP BY t.id
      ORDER BY total_seconds DESC
    ''', args);

    return result;
  }
}
