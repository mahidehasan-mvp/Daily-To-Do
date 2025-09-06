import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:daily_to_do/features/auth/data/auth_repository.dart';
import 'package:daily_to_do/features/auth/data/auth_service.dart';
import 'package:daily_to_do/features/tasks/data/tasks_repository.dart';
import 'package:daily_to_do/features/tasks/domain/task.dart';
import 'package:daily_to_do/shared/services/notification_service.dart';
import 'package:daily_to_do/shared/services/repository_interfaces.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

// Auth Providers
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthRepositoryImpl(authService);
});

final authStateChangesProvider = StreamProvider<auth.User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

// Task Providers
final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  final userAsyncValue = ref.watch(authStateChangesProvider);
  final user = userAsyncValue.asData?.value;

  if (user == null) {
    // If the user is not logged in, this provider should not be used.
    // The UI should handle this state and not attempt to access tasks.
    throw UnimplementedError('TasksRepository requires an authenticated user.');
  }

  final firestore = FirebaseFirestore.instance;
  final taskBox = Hive.box<Task>('tasks');
  return TasksRepositoryImpl(firestore, taskBox, user.uid);
});

// Notification Service Provider
// Note: This is initialized in main.dart and the value is provided.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  // This is a placeholder and should not be used directly without overriding.
  throw UnimplementedError(
      'NotificationService must be initialized and provided in the ProviderScope');
});
