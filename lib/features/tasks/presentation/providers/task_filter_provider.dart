import 'package:daily_to_do/features/tasks/domain/priority.dart';
import 'package:daily_to_do/features/tasks/domain/task_filter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final taskFilterProvider =
    StateNotifierProvider<TaskFilterNotifier, TaskFilter>((ref) {
  return TaskFilterNotifier();
});

class TaskFilterNotifier extends StateNotifier<TaskFilter> {
  TaskFilterNotifier() : super(const TaskFilter());

  void setSearchQuery(String searchQuery) {
    state = state.copyWith(searchQuery: searchQuery);
  }

  void setPriority(Priority priority) {
    state = state.copyWith(priority: priority);
  }

  void setDueDate(DateTime? dueDate) {
    state = state.copyWith(dueDate: dueDate);
  }

  void clearFilters() {
    state = const TaskFilter();
  }
}
