import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _userModel;
  bool _isLoading = false;

  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _authService.currentUser != null;

  bool get isEmailVerified {
    User? user = _authService.currentUser;
    return user?.emailVerified ?? false;
  }

  void setUserModel(UserModel? user) {
    _userModel = user;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> checkCurrentUser() async {
    User? currentUser = _authService.currentUser;
    if (currentUser != null) {
      _isLoading = true;
      try {
        await currentUser.reload();
      } catch (_) {}
      _userModel = await _authService.getUserDetails(currentUser.uid);
      _isLoading = false;
      notifyListeners();
    }
  }

  // 📝 Register Call
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    _setLoading(true);
    try {
      _userModel = await _authService.signUp(
        name: name,
        email: email,
        password: password,
        role: role,
      );

      User? user = _authService.currentUser;
      if (user != null && !user.emailVerified) {
        try {
          await user.sendEmailVerification();
        } catch (_) {}
      }

      _setLoading(false);
      _showToast("Account created successfully!");
      return true;
    } catch (e) {
      _setLoading(false);
      _showToast(e.toString());
      return false;
    }
  }

  // 🔑 Clean Login Call
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      _userModel = await _authService.signIn(
        email: email,
        password: password,
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _showToast(e.toString());
      return false;
    }
  }

  // 📄 PROFILE RESUME UPLOAD METHOD
  Future<bool> uploadAndSaveResume() async {
    if (_userModel == null) return false;

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );

      if (result != null && result.files.single.path != null) {
        _setLoading(true);

        File file = File(result.files.single.path!);
        
        // Upload file via AuthService / Storage Service
        String? uploadedUrl = await _authService.uploadResumeToStorage(file, _userModel!.uid);

        if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
          bool updated = await updateUserProfile(
            name: _userModel!.name,
            resumeUrl: uploadedUrl,
          );

          _setLoading(false);
          if (updated) {
            _showToast("Resume uploaded & saved to Profile!");
            return true;
          }
        }
      }
    } catch (e) {
      _showToast("Error uploading resume: ${e.toString()}");
    }

    _setLoading(false);
    return false;
  }

  // 🛠️ UPDATE CANDIDATE PROFILE METHOD
  Future<bool> updateUserProfile({
    required String name,
    String? resumeUrl,
  }) async {
    if (_userModel == null) return false;
    _setLoading(true);

    bool success = await _authService.updateUserProfile(
      uid: _userModel!.uid,
      name: name,
      resumeUrl: resumeUrl,
    );

    if (success) {
      await checkCurrentUser();
      _showToast("Profile updated successfully!");
    } else {
      _showToast("Failed to update profile.");
    }

    _setLoading(false);
    return success;
  }

  // 🏢 UPDATE RECRUITER / COMPANY INFO METHOD
  Future<bool> updateCompanyInfo({
    required String companyName,
    required String companyLogo,
  }) async {
    if (_userModel == null) return false;
    _setLoading(true);

    try {
      _userModel = _userModel!.copyWith(
        name: companyName,
        profilePic: companyLogo,
      );
      notifyListeners();

      _setLoading(false);
      _showToast("Company Info updated successfully!");
      return true;
    } catch (e) {
      _setLoading(false);
      _showToast("Failed to update company info.");
      return false;
    }
  }

  // Resend Verification
  Future<void> resendVerificationEmail() async {
    try {
      User? user = _authService.currentUser;
      if (user != null) {
        await user.sendEmailVerification();
        _showToast("Verification link sent!");
      }
    } catch (e) {
      _showToast("Could not send verification email.");
    }
  }

  // Reset Password
  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    try {
      await _authService.sendPasswordReset(email);
      _setLoading(false);
      _showToast("Password reset link sent to your email!");
      return true;
    } catch (e) {
      _setLoading(false);
      _showToast(e.toString());
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _authService.signOut();
    _userModel = null;
    notifyListeners();
  }

  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black,
      textColor: Colors.white,
    );
  }
}