import 'package:hive/hive.dart';
import 'package:to_do_app/features/home/data/models/task_model.dart';

class TaskRepo {
  Future<Box<TaskModel>> _getUserBox(String email) async {
    final sanitizedEmail = email.replaceAll(RegExp(r'[^\w]'), '_');
    return await Hive.openBox<TaskModel>('tasks_$sanitizedEmail');
  }

  Future<List<TaskModel>> getTasks(String email) async {
    final box = await _getUserBox(email);
    return box.values.toList();
  }

  Future<void> addTask(TaskModel task, String email) async {
    final box = await _getUserBox(email);
    await box.put(task.id, task);
  }

  Future<void> updateTask(TaskModel task, String email) async {
    final box = await _getUserBox(email);
    await box.put(task.id, task);
  }

  Future<void> deleteTask(String taskId, String email) async {
    final box = await _getUserBox(email);
    await box.delete(taskId);
  }
}
