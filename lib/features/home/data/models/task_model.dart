import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 1)
class TaskModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String title;

  @HiveField(3)
  String date;

  @HiveField(4)
  String time;

  @HiveField(5)
  String priority;

  @HiveField(6)
  bool completed;

  TaskModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.date,
    required this.time,
    required this.priority,
    required this.completed,
  });
}