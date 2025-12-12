import '../../domain/entities/task_step.dart';

class TaskStepModel extends TaskStep {
  const TaskStepModel({
    required super.id,
    required super.taskId,
    required super.title,
    super.isCompleted,
    required super.createdAt,
  });

  factory TaskStepModel.fromEntity(TaskStep step) {
    return TaskStepModel(
      id: step.id,
      taskId: step.taskId,
      title: step.title,
      isCompleted: step.isCompleted,
      createdAt: step.createdAt,
    );
  }

  factory TaskStepModel.fromJson(Map<String, dynamic> json) {
    return TaskStepModel(
      id: json['id'],
      taskId: json['task_id'],
      title: json['title'],
      isCompleted: (json['is_completed'] as int) == 1,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'task_id': taskId,
      'title': title,
      'is_completed': isCompleted ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
