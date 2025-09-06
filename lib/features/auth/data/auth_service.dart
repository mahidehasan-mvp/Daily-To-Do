import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  final auth.FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  AuthService({auth.FirebaseAuth? firebaseAuth, GoogleSignIn? googleSignIn})
      : _firebaseAuth = firebaseAuth ?? auth.FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  Future<auth.User?> signInWithGoogle() async {
    if (kIsWeb) {
      final auth.GoogleAuthProvider googleProvider = auth.GoogleAuthProvider();
      try {
        final auth.UserCredential userCredential =
            await _firebaseAuth.signInWithPopup(googleProvider);
        return userCredential.user;
      } catch (e, s) {
        log(
          'Error during Google sign-in on web',
          error: e,
          stackTrace: s,
          name: 'AuthService',
        );
        return null;
      }
    } else {
      try {
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          // The user canceled the sign-in
          return null;
        }
        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;
        final auth.AuthCredential credential =
            auth.GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        final auth.UserCredential userCredential =
            await _firebaseAuth.signInWithCredential(credential);
        return userCredential.user;
      } catch (e, s) {
        log(
          'Error during Google sign-in on mobile',
          error: e,
          stackTrace: s,
          name: 'AuthService',
        );
        return null;
      }
    }
  }

  Stream<auth.User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
  }
}
