import 'package:daily_to_do/features/tasks/domain/priority.dart';
import 'package:daily_to_do/features/tasks/domain/recurrence.dart';
import 'package:daily_to_do/features/tasks/domain/task.dart';
import 'package:daily_to_do/features/tasks/presentation/providers/filtered_tasks_provider.dart';
import 'package:daily_to_do/features/tasks/presentation/providers/task_filter_provider.dart';
import 'package:daily_to_do/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:daily_to_do/features/tasks/presentation/widgets/task_list_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:chrono_dart/chrono_dart.dart';
import 'package:intl/intl.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(filteredTasksProvider);
    final quickTaskController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: TaskSearchDelegate(ref),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(context, ref),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: tasksAsync.when(
              data: (tasks) => ReorderableListView(
                onReorder: (oldIndex, newIndex) {
                  ref
                      .read(tasksProvider.notifier)
                      .updateTaskOrder(oldIndex, newIndex);
                },
                children: [
                  for (int i = 0; i < tasks.length; i++)
                    TaskListItem(
                      key: ValueKey(tasks[i].id),
                      task: tasks[i],
                      index: i,
                      onLongPress: _showAddTaskDialog,
                    ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: Text('Error: $error')),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: quickTaskController,
              decoration: InputDecoration(
                labelText: 'Quick Task (e.g., "Buy milk tomorrow 5pm")',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    final text = quickTaskController.text;
                    if (text.isNotEmpty) {
                      final result = Chrono.casual.parse(text);
                      final title = result.isEmpty
                          ? text
                          : text.substring(0, result.first.index).trim();
                      final dueDate =
                          result.isEmpty ? null : result.first.start.date();

                      final newTask = Task(
                        id: const Uuid().v4(),
                        title: title,
                        dueDate: dueDate,
                        position: 0, // This will be updated by the notifier
                      );
                      ref.read(tasksProvider.notifier).addTask(newTask);
                      quickTaskController.clear();
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context, WidgetRef ref, [Task? task]) {
    final titleController = TextEditingController(text: task?.title);
    final descriptionController =
        TextEditingController(text: task?.description);
    var priority = task?.priority ?? Priority.none;
    var dueDate = task?.dueDate;
    var reminder = task?.reminder;
    var recurrence = task?.recurrence ?? Recurrence.none;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(task == null ? 'Add Task' : 'Edit Task'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    TextField(
                      controller: descriptionController,
                      decoration:
                          const InputDecoration(labelText: 'Description'),
                    ),
                    DropdownButton<Priority>(
                      value: priority,
                      onChanged: (value) {
                        setState(() {
                          priority = value!;
                        });
                      },
                      items: Priority.values
                          .map(
                            (priority) => DropdownMenuItem(
                              value: priority,
                              child: Text(priority.toString().split('.').last),
                            ),
                          )
                          .toList(),
                    ),
                    ListTile(
                      title: const Text('Due Date'),
                      subtitle: Text(dueDate == null
                          ? 'Not set'
                          : DateFormat.yMd().add_jm().format(dueDate!)),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: dueDate ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2101),
                        );
                        if (picked != null) {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(
                                dueDate ?? DateTime.now()),
                          );
                          if (time != null) {
                            setState(() {
                              dueDate = DateTime(picked.year, picked.month,
                                  picked.day, time.hour, time.minute);
                            });
                          }
                        }
                      },
                    ),
                    ListTile(
                      title: const Text('Reminder'),
                      subtitle: Text(reminder == null
                          ? 'Not set'
                          : DateFormat.yMd().add_jm().format(reminder!)),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: reminder ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2101),
                        );
                        if (picked != null) {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(
                                reminder ?? DateTime.now()),
                          );
                          if (time != null) {
                            setState(() {
                              reminder = DateTime(picked.year, picked.month,
                                  picked.day, time.hour, time.minute);
                            });
                          }
                        }
                      },
                    ),
                    DropdownButton<Recurrence>(
                      value: recurrence,
                      onChanged: (value) {
                        setState(() {
                          recurrence = value!;
                        });
                      },
                      items: Recurrence.values
                          .map(
                            (recurrence) => DropdownMenuItem(
                              value: recurrence,
                              child:
                                  Text(recurrence.toString().split('.').last),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    final title = titleController.text;
                    if (title.isNotEmpty) {
                      final newTask = Task(
                        id: task?.id ?? const Uuid().v4(),
                        title: title,
                        description: descriptionController.text,
                        isCompleted: task?.isCompleted ?? false,
                        dueDate: dueDate,
                        position: task?.position ??
                            0, // This will be updated by the notifier
                        priority: priority,
                        reminder: reminder,
                        recurrence: recurrence,
                      );
                      if (task == null) {
                        ref.read(tasksProvider.notifier).addTask(newTask);
                      } else {
                        ref.read(tasksProvider.notifier).updateTask(newTask);
                      }
                      Navigator.of(context).pop();
                    }
                  },
                  child: Text(task == null ? 'Add' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showFilterDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filter Tasks'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Priority>(
                value: ref.watch(taskFilterProvider).priority,
                onChanged: (value) {
                  ref.read(taskFilterProvider.notifier).setPriority(value!);
                },
                items: Priority.values
                    .map(
                      (priority) => DropdownMenuItem(
                        value: priority,
                        child: Text(priority.toString().split('.').last),
                      ),
                    )
                    .toList(),
                decoration: const InputDecoration(labelText: 'Priority'),
              ),
              ListTile(
                title: const Text('Due Date'),
                subtitle: Text(ref.watch(taskFilterProvider).dueDate == null
                    ? 'Not set'
                    : DateFormat.yMd()
                        .format(ref.watch(taskFilterProvider).dueDate!)),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate:
                        ref.watch(taskFilterProvider).dueDate ?? DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                  );
                  ref.read(taskFilterProvider.notifier).setDueDate(picked);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                ref.read(taskFilterProvider.notifier).clearFilters();
                Navigator.of(context).pop();
              },
              child: const Text('Clear'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }
}

class TaskSearchDelegate extends SearchDelegate {
  final WidgetRef ref;

  TaskSearchDelegate(this.ref);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
          ref.read(taskFilterProvider.notifier).setSearchQuery('');
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        ref.read(taskFilterProvider.notifier).setSearchQuery('');
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    // The user has submitted the search.
    // The filter is already applied as the user types in `buildSuggestions`.
    // We can close the search view and show the filtered list.
    close(context, null);
    return const SizedBox.shrink();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    // Update the search query on every keystroke to provide live filtering.
    ref.read(taskFilterProvider.notifier).setSearchQuery(query);

    // Suggestions can be built here, but for this app, we are filtering the main list directly.
    // Returning a SizedBox.shrink() because the main screen behind the search delegate is already rebuilding with the filtered list.
    return const SizedBox.shrink();
  }
}
