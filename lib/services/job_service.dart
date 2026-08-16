import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/job_model.dart';

class JobService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 1. Fetch All Jobs Stream (Real-time update ke liye)
  Stream<List<JobModel>> getJobsStream() {
    return _firestore
        .collection('jobs')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => JobModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // 2. Post a New Job (Recruiter Only)
  Future<bool> createJob(JobModel job) async {
    try {
      DocumentReference docRef = _firestore.collection('jobs').doc();
      JobModel newJob = JobModel(
        id: docRef.id,
        title: job.title,
        companyName: job.companyName,
        companyLogo: job.companyLogo,
        location: job.location,
        salary: job.salary,
        jobType: job.jobType,
        category: job.category,
        description: job.description,
        requirements: job.requirements,
        recruiterId: job.recruiterId,
        createdAt: DateTime.now(),
      );

      await docRef.set(newJob.toMap());
      return true;
    } catch (e) {
      print("Error creating job: $e");
      return false;
    }
  }

  // 3. Apply for a Job (Job Seeker Only)
  Future<bool> applyForJob({
    required String jobId,
    required String applicantId,
    required String applicantName,
    required String applicantEmail,
    required String resumeUrl,
  }) async {
    try {
      await _firestore.collection('applications').add({
        'jobId': jobId,
        'applicantId': applicantId,
        'applicantName': applicantName,
        'applicantEmail': applicantEmail,
        'resumeUrl': resumeUrl,
        'appliedAt': DateTime.now().toIso8601String(),
        'status': 'Pending', // Pending, Reviewed, Shortlisted, Rejected
      });
      return true;
    } catch (e) {
      print("Error applying for job: $e");
      return false;
    }
  }

  // 4. Check if User Already Applied for a Job
  Future<bool> hasUserApplied(String jobId, String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('applications')
          .where('jobId', isEqualTo: jobId)
          .where('applicantId', isEqualTo: userId)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}