import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_selector/file_selector.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import 'storage_service.dart'; // 👈 StorageService import kar di hai

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  // 1. Sign Up (Email & Password + Firestore Record + Verification Email + Immediate Sign Out)
  Future<UserModel?> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      User? user = result.user;
      if (user != null) {
        await user.updateDisplayName(name);

        // 📩 Verification Email
        await user.sendEmailVerification();

        UserModel newUser = UserModel(
          uid: user.uid,
          name: name,
          email: email.trim(),
          role: role,
          createdAt: DateTime.now(),
        );

        await _firestore.collection('users').doc(user.uid).set(newUser.toMap());

        // 🔒 Auto-login block: Account bante hi Sign Out karwayen
        await _auth.signOut();

        return newUser;
      }
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Registration failed. Please try again.';
    }
    return null;
  }

  // 2. Sign In
  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      if (result.user != null) {
        return await getUserDetails(result.user!.uid);
      }
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Login failed. Check your credentials.';
    }
    return null;
  }

  // 3. Get Current Logged In User Details
  Future<UserModel?> getUserDetails(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      print("Error fetching user data: $e");
    }
    return null;
  }

  // 4. Update User Profile Details
  Future<bool> updateUserProfile({
    required String uid,
    required String name,
    String? resumeUrl,
  }) async {
    try {
      Map<String, dynamic> updateData = {'name': name};
      if (resumeUrl != null && resumeUrl.isNotEmpty) {
        updateData['resumeUrl'] = resumeUrl;
      }

      await _firestore.collection('users').doc(uid).update(updateData);

      if (_auth.currentUser != null) {
        await _auth.currentUser!.updateDisplayName(name);
      }

      return true;
    } catch (e) {
      print("Error updating profile: $e");
      return false;
    }
  }

  // 📄 5. Upload Resume To Storage Method (FIXED MISSING METHOD)
  Future<String?> uploadResumeToStorage(File file, String uid) async {
    try {
      XFile xFile = XFile(file.path);
      String? downloadUrl = await StorageService.uploadResumeToCloudinary(xFile);
      return downloadUrl;
    } catch (e) {
      print("Error uploading resume in AuthService: $e");
      return null;
    }
  }

  // 6. Password Reset
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Failed to send reset email.';
    }
  }

  // 7. Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}