import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  User? _user;

  AuthService() {
    _firebaseAuth.authStateChanges().listen((user) {
      _user = user;
      notifyListeners();
      if (_user != null) {
        _ensureUserDocumentExists(); // Ensure user document exists
      }
    });
  }

  User? get user => _user;

  bool get isAuthenticated => _user != null;

  Future<void> signIn(String email, String password) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw e.message ?? "An unknown error occurred";
    }
  }

  Future<void> signUp(String email, String password, String role) async {
    try {

      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) {
        throw Exception("User creation failed. Please try again.");
      }


      await firestore.collection('users').doc(user.uid).set({
        'isActive': true,
        'email': email,
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
      });

    } on FirebaseAuthException catch (e) {
      throw e.message ?? "An unknown error occurred";
    } catch (e) {
      throw "Sign-up failed: ${e.toString()}";
    }
  }


  Future<void> updateUsername(String newUsername) async {
    try {
      await user?.updateDisplayName(newUsername);  // Update auth display name
      await user?.reload();  // Reload the user to reflect changes in auth instance

      // Now, update Firestore document with the new username
      if (user != null) {
        await firestore.collection('users').doc(user!.uid).update({
          'displayName': newUsername,
        });
      }

      // Fetch the updated user and notify listeners
      _user = _firebaseAuth.currentUser;
      notifyListeners();
    } catch (e) {
      print('Error updating username: $e');
      // Handle error (show error message to user if necessary)
    }
  }

  Future<void> _ensureUserDocumentExists() async {
    if (user != null) {
      final docSnapshot = await firestore.collection('users').doc(user!.uid).get();
      if (!docSnapshot.exists) {
        await firestore.collection('users').doc(user!.uid).set({
          'isActive': true,
          'email': user!.email,
        });
      }
    }
  }

  Future<void> signOut() async {
    await _updateUserActiveStatus(false);
    await _firebaseAuth.signOut();
  }

  Future<void> _updateUserActiveStatus(bool isActive) async {
    if (user != null) {
      await firestore.collection('users').doc(user!.uid).update({
        'isActive': isActive,
      });
      notifyListeners();
    }
  }

  Future<String?> getUserRole(String uid) async {
    try {
      final doc = await firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc['role']; // Assuming 'role' field is saved during sign up
      } else {
        return null;
      }
    } catch (e) {
      print('Error getting user role: $e');
      return null;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
