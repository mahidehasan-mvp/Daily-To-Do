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
  final user = ref.watch(authStateChangesProvider).asData?.value;

  if (user == null) {
    throw UnimplementedError('TasksRepository requires an authenticated user.');
  }

  return TasksRepositoryImpl(
    FirebaseFirestore.instance,
    Hive.box<Task>('tasks'),
    user.uid,
  );
});

// Notification Service Provider
final notificationServiceProvider = Provider<NotificationService>((ref) {
  throw UnimplementedError(
      'NotificationService must be initialized and provided in the ProviderScope');
});
