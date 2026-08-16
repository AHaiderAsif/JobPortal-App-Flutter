import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../models/job_model.dart';
import '../models/user_model.dart';
import '../services/job_service.dart';

class JobProvider extends ChangeNotifier {
  final JobService _jobService = JobService();

  List<JobModel> _allJobs = [];
  List<JobModel> _filteredJobs = [];
  final List<String> _savedJobIds = []; // 📌 Dynamic Bookmark State
  bool _isLoading = false;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  double _minSalary = 0;

  List<JobModel> get jobs => _filteredJobs;
  List<JobModel> get savedJobs =>
      _allJobs.where((job) => _savedJobIds.contains(job.id)).toList();
  List<String> get savedJobIds => _savedJobIds;
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  // Real-time Jobs Stream Listener
  void listenToJobs() {
    _setLoading(true);
    _jobService.getJobsStream().listen((jobList) {
      _allJobs = jobList;
      _applyFilters();
      _setLoading(false);
    });
  }

  // Filter Jobs by Category, Query or Salary
  void filterJobs({String? category, String? query, double? minSalary}) {
    if (category != null) _selectedCategory = category;
    if (query != null) _searchQuery = query.toLowerCase().trim();
    if (minSalary != null) _minSalary = minSalary;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredJobs = _allJobs.where((job) {
      bool matchesCategory = _selectedCategory == 'All' ||
          job.category.toLowerCase() == _selectedCategory.toLowerCase() ||
          job.jobType.toLowerCase() == _selectedCategory.toLowerCase();

      bool matchesSearch = _searchQuery.isEmpty ||
          job.title.toLowerCase().contains(_searchQuery) ||
          job.companyName.toLowerCase().contains(_searchQuery) ||
          job.location.toLowerCase().contains(_searchQuery);

      // 💰 Salary Filter Check (Resolves '_minSalary' unused warning)
      bool matchesSalary = true;
      if (_minSalary > 0) {
        double parsedSalary = _parseSalary(job.salary);
        matchesSalary = parsedSalary >= _minSalary;
      }

      return matchesCategory && matchesSearch && matchesSalary;
    }).toList();

    notifyListeners();
  }

  // Helper method to convert salary string (e.g. '$100k' or '50000') into double
  double _parseSalary(String salaryStr) {
    try {
      String cleaned = salaryStr.replaceAll(RegExp(r'[^0-9.]'), '');
      if (cleaned.isEmpty) return 0;
      double val = double.tryParse(cleaned) ?? 0;
      if (salaryStr.toLowerCase().contains('k')) {
        val *= 1000;
      }
      return val;
    } catch (_) {
      return 0;
    }
  }

  // Toggle Save/Bookmark Job
  void toggleSaveJob(String jobId) {
    if (_savedJobIds.contains(jobId)) {
      _savedJobIds.remove(jobId);
      _showToast("Removed from saved jobs.");
    } else {
      _savedJobIds.add(jobId);
      _showToast("Job saved successfully!");
    }
    notifyListeners();
  }

  bool isJobSaved(String jobId) => _savedJobIds.contains(jobId);

  // Post Job Call
  Future<bool> postJob(JobModel job) async {
    _setLoading(true);
    bool success = await _jobService.createJob(job);
    _setLoading(false);

    if (success) {
      _showToast("Job Posted Successfully!");
    } else {
      _showToast("Failed to post job.");
    }
    return success;
  }

  // 🛠️ SMART APPLY JOB CALL (DUPLICATE CHECK + AUTO PROFILE CV)
  Future<bool> applyToJob({
    required String jobId,
    required UserModel userModel,
  }) async {
    // 1. Profile CV Validation Check
    if (userModel.resumeUrl == null || userModel.resumeUrl!.trim().isEmpty) {
      _showToast("Pehle apni Profile me Resume/CV upload karein!");
      return false;
    }

    _setLoading(true);

    try {
      // 2. Duplicate Application Check in Firestore
      final existingApp = await FirebaseFirestore.instance
          .collection('applications')
          .where('jobId', isEqualTo: jobId)
          .where('applicantId', isEqualTo: userModel.uid)
          .get();

      if (existingApp.docs.isNotEmpty) {
        _setLoading(false);
        // _showToast("Already Applied");
        return false;
      }

      // 3. Submit Application with Profile Resume
      bool success = await _jobService.applyForJob(
        jobId: jobId,
        applicantId: userModel.uid,
        applicantName: userModel.name,
        applicantEmail: userModel.email,
        resumeUrl: userModel.resumeUrl!,
      );

      _setLoading(false);

      if (success) {
        _showToast("Application Submitted Successfully!");
      } else {
        _showToast("Failed to submit application.");
      }

      return success;
    } catch (e) {
      _setLoading(false);
      _showToast("Error: ${e.toString()}");
      return false;
    }
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _showToast(String msg) {
    Fluttertoast.showToast(
      msg: msg,
      backgroundColor: Colors.black,
      textColor: Colors.white,
    );
  }
}