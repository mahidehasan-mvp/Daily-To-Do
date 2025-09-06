import 'package:daily_to_do/features/tasks/domain/task.dart';
import 'package:daily_to_do/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class TaskListItem extends ConsumerWidget {
  final Task task;
  final int index;
  final void Function(BuildContext context, WidgetRef ref, Task? task)
      onLongPress;

  const TaskListItem({
    super.key,
    required this.task,
    required this.index,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This consumer rebuilds only when the task with this specific ID changes.
    final taskToShow = ref.watch(tasksProvider.select(
      (tasks) => tasks.value!.firstWhere((t) => t.id == task.id),
    ));

    return Dismissible(
      key: ValueKey(taskToShow.id),
      background: Container(
        color: Colors.green,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(Icons.check, color: Colors.white),
      ),
      secondaryBackground: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) {
        if (direction == DismissDirection.startToEnd) {
          final updatedTask = taskToShow.copyWith(isCompleted: true);
          ref.read(tasksProvider.notifier).updateTask(updatedTask);
        } else {
          ref.read(tasksProvider.notifier).deleteTask(taskToShow.id);
        }
      },
      child: ListTile(
        title: Text(taskToShow.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (taskToShow.description != null &&
                taskToShow.description!.isNotEmpty)
              Text(taskToShow.description!),
            if (taskToShow.dueDate != null)
              Text(
                  'Due: ${DateFormat.yMd().add_jm().format(taskToShow.dueDate!)}'),
          ],
        ),
        trailing: ReorderableDragStartListener(
          index: index,
          child: const Icon(Icons.drag_handle),
        ),
        onLongPress: () => onLongPress(context, ref, taskToShow),
      ),
    );
  }
}
