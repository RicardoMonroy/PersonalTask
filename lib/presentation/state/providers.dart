import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local/database_helper.dart';
// import '../../data/repositories_impl/auth_repository_impl.dart'; // Mock
import '../../data/repositories_impl/tasks_repository_impl.dart';
import '../../data/repositories_impl/time_entries_repository_impl.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../../domain/repositories/time_entries_repository.dart';
import '../../domain/entities/pillar.dart';
import '../../domain/entities/task.dart';

// Database
final databaseHelperProvider = Provider<DatabaseHelper>((ref) => DatabaseHelper());

// Repositories
final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  return TasksRepositoryImpl(ref.watch(databaseHelperProvider));
});

final timeEntriesRepositoryProvider = Provider<TimeEntriesRepository>((ref) {
  return TimeEntriesRepositoryImpl(ref.watch(databaseHelperProvider));
});

// Current Workspace (Mock for MVP)
class CurrentWorkspaceIdNotifier extends Notifier<String> {
  @override
  String build() => 'workspace_default';
  
  void set(String id) => state = id;
}

final currentWorkspaceIdProvider = NotifierProvider<CurrentWorkspaceIdNotifier, String>(CurrentWorkspaceIdNotifier.new);

// Data Streams / Futures
final pillarsProvider = FutureProvider.autoDispose<List<Pillar>>((ref) async {
  final repo = ref.watch(tasksRepositoryProvider);
  final workspaceId = ref.watch(currentWorkspaceIdProvider);
  return repo.getPillars(workspaceId);
});

final tasksProvider = FutureProvider.autoDispose.family<List<Task>, String?>((ref, pillarId) async {
  final repo = ref.watch(tasksRepositoryProvider);
  final workspaceId = ref.watch(currentWorkspaceIdProvider);
  return repo.getTasks(workspaceId, pillarId: pillarId);
});


// Report State
enum ReportRangeType { week, month, year }

class ReportRangeNotifier extends Notifier<ReportRangeType> {
  @override
  ReportRangeType build() => ReportRangeType.week;

  void set(ReportRangeType type) => state = type;
}

final reportRangeTypeProvider = NotifierProvider<ReportRangeNotifier, ReportRangeType>(ReportRangeNotifier.new);

final reportDateRangeProvider = Provider.autoDispose<(DateTime, DateTime)>((ref) {
  final type = ref.watch(reportRangeTypeProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day, 23, 59, 59);

  DateTime start;
  switch (type) {
    case ReportRangeType.week:
      // Last 7 days
      start = today.subtract(const Duration(days: 6)); 
      break;
    case ReportRangeType.month:
       // Current Month? Or last 30 days? User said "by month", usually implies "This Month" or "Last 30 Days".
       // Let's do "Last 30 days" for rolling window consistency with "Last 7 days".
       // OR "Current Month" (1st to Today).
       // "Last 7 days" is good for trends.
       // "This Month" is better for monthly budgeting.
       // Let's stick to Rolling Windows for now: Last 7 days, Last 30 days, Last 365 days. 
       // It's easier to verify than "start of week".
       // Actually, standard "Week" usually means Mon-Sun.
       // Let's do Rolling for simplicity unless user complains.
       start = today.subtract(const Duration(days: 30));
       break;
    case ReportRangeType.year:
       start = today.subtract(const Duration(days: 365));
       break;
  }
  return (start, today);
});

final recentTasksProvider = FutureProvider.autoDispose<List<Task>>((ref) async {
  final repo = ref.watch(tasksRepositoryProvider);
  final workspaceId = ref.watch(currentWorkspaceIdProvider);
  return repo.getRecentTasks(workspaceId);
});

final taskDurationsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final repo = ref.watch(timeEntriesRepositoryProvider);
  final workspaceId = ref.watch(currentWorkspaceIdProvider);
  final range = ref.watch(reportDateRangeProvider);
  return repo.getTaskDurations(workspaceId, start: range.$1, end: range.$2);
});

final pillarDistributionProvider = FutureProvider.autoDispose<Map<String, double>>((ref) async {
  final repo = ref.watch(timeEntriesRepositoryProvider);
  final workspaceId = ref.watch(currentWorkspaceIdProvider);
  final range = ref.watch(reportDateRangeProvider);
  return repo.getDurationByPillar(workspaceId, start: range.$1, end: range.$2);
});

final dailyFocusProvider = FutureProvider.autoDispose<Map<DateTime, double>>((ref) async {
  final repo = ref.watch(timeEntriesRepositoryProvider);
  final workspaceId = ref.watch(currentWorkspaceIdProvider);
  final range = ref.watch(reportDateRangeProvider);
  return repo.getDailyDuration(workspaceId, range.$1, range.$2);
});

