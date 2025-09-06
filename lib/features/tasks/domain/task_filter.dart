import 'package:daily_to_do/features/tasks/domain/priority.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_filter.freezed.dart';

@freezed
class TaskFilter with _$TaskFilter {
  const factory TaskFilter({
    String? searchQuery,
    @Default(Priority.none) Priority priority,
    DateTime? dueDate,
  }) = _TaskFilter;
}
