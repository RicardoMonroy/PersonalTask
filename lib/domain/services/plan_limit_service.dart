import '../entities/workspace.dart';
import '../entities/plan.dart';

abstract class PlanLimitService {
  Future<bool> canCreatePillar(Workspace workspace);
  Future<bool> canCreateTask(Workspace workspace);
  Future<bool> canAddMember(Workspace workspace);
  Future<int> getMaxPillars(Plan plan);
  Future<int> getMaxTasks(Plan plan);
}
