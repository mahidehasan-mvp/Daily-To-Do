import 'package:daily_to_do/features/tasks/domain/task.dart';
import 'package:daily_to_do/features/tasks/presentation/providers/task_filter_provider.dart';
import 'package:daily_to_do/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final filteredTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final tasksAsync = ref.watch(tasksProvider);
  final filter = ref.watch(taskFilterProvider);

  return tasksAsync.when(
    data: (tasks) {
      var filteredTasks = tasks;

      if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
        filteredTasks = filteredTasks
            .where((task) =>
                task.title
                    .toLowerCase()
                    .contains(filter.searchQuery!.toLowerCase()) ||
                (task.description
                        ?.toLowerCase()
                        .contains(filter.searchQuery!.toLowerCase()) ??
                    false))
            .toList();
      }

      if (filter.priority != null) {
        filteredTasks = filteredTasks
            .where((task) => task.priority == filter.priority)
            .toList();
      }

      if (filter.dueDate != null) {
        filteredTasks = filteredTasks
            .where((task) =>
                task.dueDate != null &&
                task.dueDate!.year == filter.dueDate!.year &&
                task.dueDate!.month == filter.dueDate!.month &&
                task.dueDate!.day == filter.dueDate!.day)
            .toList();
      }

      return AsyncValue.data(filteredTasks);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stackTrace) => AsyncValue.error(error, stackTrace),
  );
});
