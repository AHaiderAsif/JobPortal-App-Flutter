import 'package:cloud_firestore/cloud_firestore.dart';

class JobModel {
  final String id;
  final String title;
  final String companyName;
  final String companyLogo;
  final String location;
  final String salary;
  final String jobType; // 'Full-Time', 'Part-Time', 'Remote', 'Contract'
  final String experienceLevel; // 'Entry', 'Mid', 'Senior'
  final String category;
  final String description;
  final List<String> requirements;
  final List<String> skills; // e.g., ['Flutter', 'Firebase', 'Dart']
  final String recruiterId;
  final bool isActive; // Open or Closed job
  final int applicantCount; // Total candidates who applied
  final DateTime createdAt;
  final DateTime? deadline;

  JobModel({
    required this.id,
    required this.title,
    required this.companyName,
    required this.companyLogo,
    required this.location,
    required this.salary,
    required this.jobType,
    this.experienceLevel = 'Entry',
    required this.category,
    required this.description,
    required this.requirements,
    this.skills = const [],
    required this.recruiterId,
    this.isActive = true,
    this.applicantCount = 0,
    required this.createdAt,
    this.deadline,
  });

  // Convert JobModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'companyName': companyName,
      'companyLogo': companyLogo,
      'location': location,
      'salary': salary,
      'jobType': jobType,
      'experienceLevel': experienceLevel,
      'category': category,
      'description': description,
      'requirements': requirements,
      'skills': skills,
      'recruiterId': recruiterId,
      'isActive': isActive,
      'applicantCount': applicantCount,
      'createdAt': Timestamp.fromDate(createdAt), // Firestore Native Timestamp
      'deadline': deadline != null ? Timestamp.fromDate(deadline!) : null,
    };
  }

  // Create JobModel from Firestore Document
  factory JobModel.fromMap(Map<String, dynamic> map, String docId) {
    // Helper function to safely parse DateTime from Timestamp or String
    DateTime parseDate(dynamic dateVal) {
      if (dateVal is Timestamp) {
        return dateVal.toDate();
      } else if (dateVal is String) {
        return DateTime.tryParse(dateVal) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return JobModel(
      id: docId,
      title: map['title'] ?? '',
      companyName: map['companyName'] ?? '',
      companyLogo: map['companyLogo'] ?? '',
      location: map['location'] ?? '',
      salary: map['salary'] ?? '',
      jobType: map['jobType'] ?? 'Full-Time',
      experienceLevel: map['experienceLevel'] ?? 'Entry',
      category: map['category'] ?? 'General',
      description: map['description'] ?? '',
      requirements: List<String>.from(map['requirements'] ?? []),
      skills: List<String>.from(map['skills'] ?? []),
      recruiterId: map['recruiterId'] ?? '',
      isActive: map['isActive'] ?? true,
      applicantCount: map['applicantCount'] ?? 0,
      createdAt: parseDate(map['createdAt']),
      deadline: map['deadline'] != null ? parseDate(map['deadline']) : null,
    );
  }

  // CopyWith Method for easy state updates
  JobModel copyWith({
    String? id,
    String? title,
    String? companyName,
    String? companyLogo,
    String? location,
    String? salary,
    String? jobType,
    String? experienceLevel,
    String? category,
    String? description,
    List<String>? requirements,
    List<String>? skills,
    String? recruiterId,
    bool? isActive,
    int? applicantCount,
    DateTime? createdAt,
    DateTime? deadline,
  }) {
    return JobModel(
      id: id ?? this.id,
      title: title ?? this.title,
      companyName: companyName ?? this.companyName,
      companyLogo: companyLogo ?? this.companyLogo,
      location: location ?? this.location,
      salary: salary ?? this.salary,
      jobType: jobType ?? this.jobType,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      category: category ?? this.category,
      description: description ?? this.description,
      requirements: requirements ?? this.requirements,
      skills: skills ?? this.skills,
      recruiterId: recruiterId ?? this.recruiterId,
      isActive: isActive ?? this.isActive,
      applicantCount: applicantCount ?? this.applicantCount,
      createdAt: createdAt ?? this.createdAt,
      deadline: deadline ?? this.deadline,
    );
  }
}