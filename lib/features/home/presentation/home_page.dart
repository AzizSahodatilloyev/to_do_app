import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:to_do_app/features/auth/bloc/auth_bloc.dart';
import 'package:to_do_app/features/auth/bloc/auth_event.dart';
import 'package:to_do_app/features/auth/bloc/auth_state.dart';
import 'package:to_do_app/features/home/bloc/task_bloc.dart';
import 'package:to_do_app/features/home/bloc/task_event.dart';
import 'package:to_do_app/features/home/bloc/task_state.dart';
import 'package:to_do_app/features/home/data/models/task_model.dart';
import 'package:to_do_app/features/home/presentation/home_header.dart';
import 'package:to_do_app/features/home/widgets/empty_tasks.dart';
import 'package:to_do_app/features/home/widgets/stats_cards.dart';
import 'package:to_do_app/features/home/widgets/task_item.dart';
import 'package:to_do_app/features/settings/bloc/settings_bloc.dart';
import 'package:to_do_app/features/settings/bloc/settings_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  void _loadTasks() {
    final authState = context.read<AuthBloc>().state;
    debugPrint("message state is $authState");
    if (authState is AuthAllowed) {
      context.read<TaskBloc>().add(TaskLoad(authState.user.email));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        final isDark =
            settingsState is SettingsLoaded &&
            settingsState.themeMode == 'dark';

        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF111827) : Colors.white,
          body: BlocListener<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is AuthDenied) {
                Navigator.pushReplacementNamed(context, '/login');
              } else if (state is AuthAllowed) {
                _loadTasks();
              }
            },
            child: SafeArea(
              child: Column(
                children: [
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, authState) {
                      return BlocBuilder<TaskBloc, TaskState>(
                        builder: (context, taskState) {
                          String userName = 'User';
                          int pendingCount = 0;

                          if (authState is AuthAllowed) {
                            userName = authState.user.email;
                          }

                          if (taskState is TaskLoaded) {
                            pendingCount = taskState.pendingCount;
                          }

                          return HomeHeader(
                            userName: userName,
                            pendingCount: pendingCount,
                            onLogout: () {
                              context.read<AuthBloc>().add(AuthLogout());
                            },
                            isDark: isDark,
                          );
                        },
                      );
                    },
                  ),
                  BlocBuilder<TaskBloc, TaskState>(
                    builder: (context, state) {
                      if (state is TaskLoaded) {
                        return StatsCards(
                          pendingCount: state.pendingCount,
                          completedCount: state.completedCount,
                          isDark: isDark,
                        );
                      }
                      return StatsCards(
                        pendingCount: 0,
                        completedCount: 0,
                        isDark: isDark,
                      );
                    },
                  ),
                  Expanded(
                    child: BlocBuilder<TaskBloc, TaskState>(
                      builder: (context, state) {
                        if (state is TaskLoading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (state is TaskLoaded) {
                          if (state.tasks.isEmpty) {
                            return EmptyTasks(isDark: isDark);
                          }
                          return ListView.builder(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                            itemCount: state.tasks.length,
                            itemBuilder: (context, index) {
                              final task = state.tasks[index];
                              return TaskItem(
                                task: task,
                                onToggle: () {
                                  context.read<TaskBloc>().add(
                                    TaskToggle(task),
                                  );
                                },
                                onTap: () =>
                                    _showTaskDetail(context, task, isDark),
                                onDelete: () {
                                  context.read<TaskBloc>().add(
                                    TaskDelete(task.id, task.userId),
                                  );
                                },
                                isDark: isDark,
                              );
                            },
                          );
                        } else if (state is TaskError) {
                          return Center(child: Text('Error: ${state.error}'));
                        }
                        return EmptyTasks(isDark: isDark);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddTaskDialog(context, isDark),
            backgroundColor: const Color(0xFF3B82F6),
            child: const Icon(Icons.add, size: 32),
          ),
        );
      },
    );
  }

  void _showAddTaskDialog(BuildContext context, bool isDark) {
    final titleController = TextEditingController();
    final dateController = TextEditingController();
    final timeController = TextEditingController();
    String selectedPriority = 'medium'.tr();

    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAllowed) return;

    // Store the userId outside the bottom sheet
    final userId = authState.user.email;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1F2937) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (builderContext, setState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'add_new_task'.tr(),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: titleController,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                  decoration: InputDecoration(
                    hintText: 'task_title'.tr(),
                    hintStyle: TextStyle(
                      color: isDark ? Colors.grey[600] : Colors.grey[400],
                    ),
                    filled: true,
                    fillColor: isDark
                        ? const Color(0xFF374151)
                        : Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: dateController,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        decoration: InputDecoration(
                          hintText: 'date'.tr(),
                          hintStyle: TextStyle(
                            color: isDark ? Colors.grey[600] : Colors.grey[400],
                          ),
                          filled: true,
                          fillColor: isDark
                              ? const Color(0xFF374151)
                              : Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          suffixIcon: const Icon(
                            Icons.calendar_today,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: timeController,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        decoration: InputDecoration(
                          hintText: 'time'.tr(),
                          hintStyle: TextStyle(
                            color: isDark ? Colors.grey[600] : Colors.grey[400],
                          ),
                          filled: true,
                          fillColor: isDark
                              ? const Color(0xFF374151)
                              : Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          suffixIcon: const Icon(Icons.access_time, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'priority'.tr(),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: ['high'.tr(), 'medium'.tr(), 'low'.tr()].map((
                    priority,
                  ) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => selectedPriority = priority),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: selectedPriority == priority
                                  ? _getPriorityColor(priority)
                                  : (isDark
                                        ? const Color(0xFF374151)
                                        : Colors.grey[100]),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              priority,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: selectedPriority == priority
                                    ? Colors.white
                                    : (isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600]),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      if (titleController.text.isNotEmpty &&
                          dateController.text.isNotEmpty &&
                          timeController.text.isNotEmpty) {
                        // Use the original context, not sheetContext or builderContext
                        context.read<TaskBloc>().add(
                          TaskAdd(
                            userId: userId, // Use the stored userId
                            title: titleController.text,
                            date: dateController.text,
                            time: timeController.text,
                            priority: selectedPriority,
                          ),
                        );
                        Navigator.pop(sheetContext);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'add_task'.tr(),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTaskDetail(BuildContext context, TaskModel task, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1F2937) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'task_details'.tr(),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    context.read<TaskBloc>().add(
                      TaskDelete(task.id, task.userId),
                    );
                    Navigator.pop(sheetContext);
                  },
                  icon: const Icon(Icons.delete, color: Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              task.title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 20,
                  color: isDark ? Colors.grey[400] : Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  task.date,
                  style: TextStyle(
                    fontSize: 16,
                    color: isDark ? Colors.grey[300] : Colors.black,
                  ),
                ),
                const SizedBox(width: 24),
                Icon(
                  Icons.access_time,
                  size: 20,
                  color: isDark ? Colors.grey[400] : Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  task.time,
                  style: TextStyle(
                    fontSize: 16,
                    color: isDark ? Colors.grey[300] : Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _getPriorityColor(task.priority).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${task.priority} ${'priority'.tr()}',
                style: TextStyle(
                  color: _getPriorityColor(task.priority),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  context.read<TaskBloc>().add(TaskToggle(task));
                  Navigator.pop(sheetContext);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: task.completed
                      ? Colors.grey
                      : const Color(0xFF10B981),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  task.completed
                      ? 'mark_incomplete'.tr()
                      : 'mark_complete'.tr(),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    final lowercasePriority = priority.toLowerCase();
    if (lowercasePriority.contains('high') ||
        lowercasePriority.contains('yuqori') ||
        lowercasePriority.contains('высокий')) {
      return const Color(0xFFEF4444);
    } else if (lowercasePriority.contains('medium') ||
        lowercasePriority.contains('o\'rta') ||
        lowercasePriority.contains('средний')) {
      return const Color(0xFFF59E0B);
    } else {
      return const Color(0xFF10B981);
    }
  }
}
