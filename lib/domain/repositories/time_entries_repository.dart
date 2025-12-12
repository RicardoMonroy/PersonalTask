import '../entities/time_entry.dart';

abstract class TimeEntriesRepository {
  Future<List<TimeEntry>> getTimeEntries(String workspaceId, {
    String? taskId,
    DateTime? start,
    DateTime? end,
  });
  
  Future<int> getTotalDurationForTask(String taskId);

  Future<TimeEntry> createTimeEntry(TimeEntry entry);
  Future<void> updateTimeEntry(TimeEntry entry);
  Future<void> deleteTimeEntry(String entryId);
  
  // Bulk Operations
  Future<void> deleteTimeEntriesForPillar(String pillarId);
  
  // Active Timer
  Future<TimeEntry?> getActiveTimer(String userId);
  Future<void> stopActiveTimer(String userId, DateTime endTime);

  // Reporting
  Future<Map<String, double>> getDurationByPillar(String workspaceId, {DateTime? start, DateTime? end});
  Future<Map<DateTime, double>> getDailyDuration(String workspaceId, DateTime start, DateTime end);
  Future<List<Map<String, dynamic>>> getTaskDurations(String workspaceId, {DateTime? start, DateTime? end});
}
