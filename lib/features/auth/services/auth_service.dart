import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_fundi/core/models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role, // 'client' or 'fundi'
  }) async {
    UserCredential cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    if (cred.user != null) {
      final newUser = UserModel(
        uid: cred.user!.uid,
        email: email,
        name: name,
        role: role,
        // createdAt: DateTime.now(), // We want server timestamp
      );

      final userData = newUser.toMap();
      userData['createdAt'] =
          FieldValue.serverTimestamp(); // Override with server timestamp

      await _firestore.collection('users').doc(cred.user!.uid).set(userData);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
