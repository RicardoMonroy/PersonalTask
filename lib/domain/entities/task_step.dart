import 'package:equatable/equatable.dart';

class TaskStep extends Equatable {
  final String id;
  final String taskId;
  final String title;
  final bool isCompleted;
  final DateTime createdAt;

  const TaskStep({
    required this.id,
    required this.taskId,
    required this.title,
    this.isCompleted = false,
    required this.createdAt,
  });

  TaskStep copyWith({
    String? id,
    String? taskId,
    String? title,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return TaskStep(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, taskId, title, isCompleted, createdAt];
}
