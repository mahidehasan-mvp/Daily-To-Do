import 'package:daily_to_do/features/auth/data/auth_service.dart';
import 'package:daily_to_do/features/auth/domain/user.dart';
import 'package:daily_to_do/shared/services/repository_interfaces.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;

class AuthRepositoryImpl implements AuthRepository {
  final AuthService _authService;

  AuthRepositoryImpl(this._authService);

  @override
  Stream<User?> authStateChanges() {
    return _authService.authStateChanges.map(_userFromFirebase);
  }

  @override
  Future<User?> signInWithGoogle() async {
    final firebaseUser = await _authService.signInWithGoogle();
    return _userFromFirebase(firebaseUser);
  }

  @override
  Future<void> signOut() {
    return _authService.signOut();
  }

  User? _userFromFirebase(auth.User? user) {
    if (user == null) {
      return null;
    }
    return User(
      id: user.uid,
      // Provide default values if the user's email or display name is null.
      email: user.email ?? '',
      name: user.displayName ?? 'No Name',
    );
  }
}
