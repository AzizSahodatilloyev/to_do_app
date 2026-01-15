import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/features/home/bloc/task_event.dart';
import 'package:to_do_app/features/home/bloc/task_state.dart';
import 'package:to_do_app/features/home/data/models/task_model.dart';
import 'package:to_do_app/features/home/data/repositories/task_repo.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepo taskRepo;
  TaskBloc(this.taskRepo) : super(TaskInit()) {
    on<TaskLoad>((event, emit) async {
      emit(TaskLoading());
      final tasks = await taskRepo.getTasks(event.userId);
      emit(TaskLoaded(tasks: tasks));
    });

    on<TaskAdd>((event, emit) async {
      final task = TaskModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: event.userId,
        title: event.title,
        date: event.date,
        time: event.time,
        priority: event.priority,
        completed: false,
      );
      await taskRepo.addTask(task, event.userId);
      add(TaskLoad(event.userId));
    });

    on<TaskToggle>((event, emit) async {
      event.task.completed = !event.task.completed;
      await taskRepo.updateTask(event.task, event.task.userId);
      add(TaskLoad(event.task.userId));
    });

    on<TaskDelete>((event, emit) async {
      await taskRepo.deleteTask(event.taskId, event.userId);
      add(TaskLoad(event.userId));
    });
  }
}
