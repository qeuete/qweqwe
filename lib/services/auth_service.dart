import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<void> resetPassword(String email) async {
  try {
    // trim() важен, так как лишний пробел в конце почты вызовет ошибку
    await _auth.sendPasswordResetEmail(email: email.trim());
  } on FirebaseAuthException catch (e) {
    // Можно обработать конкретные ошибки, например, если пользователя нет
    throw e.message ?? 'Произошла ошибка при сбросе пароля';
  }
}

  Future<void> register({
    required String email,
    required String password,
  }) async {
    await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    await _auth.signOut();
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}