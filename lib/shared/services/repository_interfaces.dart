import 'package:daily_to_do/features/auth/domain/user.dart';
import 'package:daily_to_do/features/settings/domain/settings.dart';
import 'package:daily_to_do/features/tasks/domain/task.dart';

abstract class AuthRepository {
  Stream<User?> authStateChanges();
  Future<User?> signInWithGoogle();
  Future<void> signOut();
}

abstract class TasksRepository {
  Future<List<Task>> getTasks();
  Future<void> addTask(Task task);
  Future<void> updateTask(Task task);
  Future<void> deleteTask(String id);
  Future<void> updateTaskOrder(List<Task> tasks);
}

abstract class SettingsRepository {
  Future<Settings> getSettings();
  Future<void> updateSettings(Settings settings);
}
