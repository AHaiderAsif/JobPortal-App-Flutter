import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role; // 'Job Seeker' or 'Recruiter'
  final String? profilePic;
  final String? resumeUrl;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.role = 'Job Seeker',
    this.profilePic,
    this.resumeUrl,
    required this.createdAt,
  });

  // Alias getter taake profilePic aur profileImageUrl dono work karein
  String? get profileImageUrl => profilePic;

  // Firestore me save karne ke liye
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'profilePic': profilePic ?? '',
      'resumeUrl': resumeUrl ?? '',
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Firestore se data read karne ke liye (Timestamp + String handling)
  factory UserModel.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic dateVal) {
      if (dateVal is Timestamp) {
        return dateVal.toDate();
      } else if (dateVal is String) {
        return DateTime.tryParse(dateVal) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'Job Seeker',
      profilePic: map['profilePic'],
      resumeUrl: map['resumeUrl'],
      createdAt: parseDate(map['createdAt']),
    );
  }

  // CopyWith Method for easy state updates
  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? role,
    String? profilePic,
    String? resumeUrl,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      profilePic: profilePic ?? this.profilePic,
      resumeUrl: resumeUrl ?? this.resumeUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}