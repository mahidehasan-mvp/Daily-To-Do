import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:daily_to_do/features/tasks/domain/task.dart';
import 'package:daily_to_do/shared/services/repository_interfaces.dart';
import 'package:hive/hive.dart';

class TasksRepositoryImpl implements TasksRepository {
  final FirebaseFirestore _firestore;
  final Box<Task> _taskBox;
  final String _userId;

  TasksRepositoryImpl(this._firestore, this._taskBox, this._userId);

  CollectionReference<Task> get _tasksCollection => _firestore
      .collection('users')
      .doc(_userId)
      .collection('tasks')
      .withConverter<Task>(
        fromFirestore: (snapshots, _) => Task.fromJson(snapshots.data()!),
        toFirestore: (task, _) => task.toJson(),
      );

  @override
  Future<void> addTask(Task task) async {
    await _tasksCollection.doc(task.id).set(task);
    await _taskBox.put(task.id, task);
  }

  @override
  Future<void> deleteTask(String id) async {
    await _tasksCollection.doc(id).delete();
    await _taskBox.delete(id);
  }

  @override
  Future<List<Task>> getTasks() async {
    try {
      final querySnapshot = await _tasksCollection.orderBy('position').get();
      final tasks = querySnapshot.docs.map((doc) => doc.data()).toList();
      await _taskBox.clear();
      for (final task in tasks) {
        await _taskBox.put(task.id, task);
      }
      return tasks;
    } catch (e) {
      // If offline, fetch from local storage
      final tasks = _taskBox.values.toList();
      tasks.sort((a, b) => a.position.compareTo(b.position));
      return tasks;
    }
  }

  @override
  Future<void> updateTask(Task task) async {
    await _tasksCollection.doc(task.id).update(task.toJson());
    await _taskBox.put(task.id, task);
  }

  @override
  Future<void> updateTaskOrder(List<Task> tasks) async {
    final batch = _firestore.batch();
    for (int i = 0; i < tasks.length; i++) {
      final task = tasks[i];
      final docRef = _tasksCollection.doc(task.id);
      batch.update(docRef, {'position': i});
      await _taskBox.put(task.id, task.copyWith(position: i));
    }
    await batch.commit();
  }
}
