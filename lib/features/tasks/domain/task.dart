import 'package:daily_to_do/features/tasks/domain/priority.dart';
import 'package:daily_to_do/features/tasks/domain/recurrence.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'task.freezed.dart';
part 'task.g.dart';

@freezed
@HiveType(typeId: 0)
class Task with _$Task {
  const factory Task({
    @HiveField(0) required String id,
    @HiveField(1) required String title,
    @HiveField(2) String? description,
    @HiveField(3) @Default(false) bool isCompleted,
    @HiveField(4) DateTime? dueDate,
    @HiveField(5) required int position,
    @HiveField(6) @Default(Priority.none) Priority priority,
    @HiveField(7) DateTime? reminder,
    @HiveField(8) @Default(Recurrence.none) Recurrence recurrence,
  }) = _Task;

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
}
