import 'package:to_do_app/features/home/data/models/task_model.dart';

abstract class TaskState {}

class TaskInit extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskModel> tasks;

  TaskLoaded({required this.tasks});

  int get pendingCount => tasks.where((t) => !t.completed).length;
  int get completedCount => tasks.where((t) => t.completed).length;
}

class TaskError extends TaskState {
  final String error;

  TaskError({required this.error});
}