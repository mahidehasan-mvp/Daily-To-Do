import 'package:daily_to_do/features/tasks/data/tasks_repository.dart';
import 'package:daily_to_do/features/tasks/domain/recurrence.dart';
import 'package:daily_to_do/features/tasks/domain/task.dart';
import 'package:daily_to_do/shared/services/notification_service.dart';
import 'package:daily_to_do/shared/services/provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final tasksProvider =
    StateNotifierProvider<TasksNotifier, AsyncValue<List<Task>>>((ref) {
  final tasksRepository = ref.watch(tasksRepositoryProvider);
  final notificationService = ref.watch(notificationServiceProvider);
  return TasksNotifier(tasksRepository, notificationService);
});

class TasksNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  final TasksRepository _tasksRepository;
  final NotificationService _notificationService;

  TasksNotifier(this._tasksRepository, this._notificationService)
      : super(const AsyncValue.loading()) {
    getTasks();
  }

  Future<void> getTasks() async {
    try {
      state = const AsyncValue.loading();
      final tasks = await _tasksRepository.getTasks();
      state = AsyncValue.data(tasks);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addTask(Task task) async {
    final oldState = state;
    final tasks = state.value ?? [];
    final newTask = task.copyWith(position: tasks.length);
    state = AsyncValue.data([...tasks, newTask]);
    try {
      await _tasksRepository.addTask(newTask);
      await _notificationService.scheduleNotification(newTask);
    } catch (e, st) {
      state = oldState;
      // Optionally, rethrow the error to be handled by the UI
    }
  }

  Future<void> updateTask(Task task) async {
    await _tasksRepository.updateTask(task);
    await _notificationService.cancelNotification(task.id);
    await _notificationService.scheduleNotification(task);

    if (task.isCompleted && task.recurrence != Recurrence.none) {
      _createNextRecurrence(task);
    }

    getTasks();
  }

  Future<void> deleteTask(String id) async {
    await _notificationService.cancelNotification(id);
    await _tasksRepository.deleteTask(id);
    getTasks();
  }

  Future<void> updateTaskOrder(int oldIndex, int newIndex) async {
    final tasks = state.value;
    if (tasks == null) return;

    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final task = tasks.removeAt(oldIndex);
    tasks.insert(newIndex, task);
    state = AsyncValue.data([...tasks]);

    await _tasksRepository.updateTaskOrder(tasks);
  }

  void _createNextRecurrence(Task task) {
    if (task.dueDate == null) return;

    DateTime nextDueDate;
    switch (task.recurrence) {
      case Recurrence.daily:
        nextDueDate = task.dueDate!.add(const Duration(days: 1));
        break;
      case Recurrence.weekly:
        nextDueDate = task.dueDate!.add(const Duration(days: 7));
        break;
      case Recurrence.monthly:
        nextDueDate = DateTime(
            task.dueDate!.year, task.dueDate!.month + 1, task.dueDate!.day);
        break;
      default:
        return;
    }

    final nextTask = task.copyWith(
      id: const Uuid().v4(),
      isCompleted: false,
      dueDate: nextDueDate,
      reminder: task.reminder != null
          ? nextDueDate.subtract(task.dueDate!.difference(task.reminder!))
          : null,
    );

    addTask(nextTask);
  }
}
