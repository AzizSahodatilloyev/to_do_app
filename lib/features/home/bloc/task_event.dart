import 'package:to_do_app/features/home/data/models/task_model.dart';

abstract class TaskEvent {}

class TaskLoad extends TaskEvent {
  final String userId;

  TaskLoad(this.userId);
}

class TaskAdd extends TaskEvent {
  final String userId;
  final String title;
  final String date;
  final String time;
  final String priority;

  TaskAdd({
    required this.userId,
    required this.title,
    required this.date,
    required this.time,
    required this.priority,
  });
}

class TaskToggle extends TaskEvent {
  final TaskModel task;

  TaskToggle(this.task);
}

class TaskDelete extends TaskEvent {
  final String taskId;
  final String userId;

  TaskDelete(this.taskId, this.userId);
}