import '../entities/task.dart';
import '../entities/task_step.dart';
import '../entities/pillar.dart';

abstract class TasksRepository {
  // Pillars
  Future<List<Pillar>> getPillars(String workspaceId);
  Future<Pillar?> getPillarById(String pillarId);
  Future<Pillar> createPillar(Pillar pillar);
  Future<void> updatePillar(Pillar pillar);
  Future<void> deletePillar(String pillarId);

  // Tasks
  Future<List<Task>> getTasks(String workspaceId, {String? pillarId});
  Future<List<Task>> getRecentTasks(String workspaceId, {int limit = 5});
  Future<Task?> getTaskById(String taskId);
  Future<Task> createTask(Task task);
  Future<void> updateTask(Task task);
  Future<void> deleteTask(String id);

  // Steps
  Future<List<TaskStep>> getSteps(String taskId);
  Future<void> createStep(TaskStep step);
  Future<void> updateStep(TaskStep step);
  Future<void> deleteStep(String stepId);
}
