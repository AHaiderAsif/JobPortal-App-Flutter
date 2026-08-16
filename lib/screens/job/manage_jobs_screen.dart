import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart'; // 👈 Imported SpinKit
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';

import 'package:job_finder/models/job_model.dart';
import 'package:job_finder/providers/auth_provider.dart';
import 'package:job_finder/screens/job/edit_job_screen.dart';

class ManageJobsScreen extends StatelessWidget {
  const ManageJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUserId = authProvider.userModel?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Manage My Posted Jobs',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // ⚡ REAL BACKEND: Recruiter ki post ki hui jobs dynamic fetch ho rahi hain
        stream: FirebaseFirestore.instance
            .collection('jobs')
            .where('recruiterId', isEqualTo: currentUserId)
            .snapshots(),
        builder: (context, snapshot) {
          // 🌀 SPINKIT LOADING INTEGRATED
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: SpinKitFadingCircle(
                color: Colors.black,
                size: 45.0,
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.work_off_outlined, size: 60, color: Colors.grey[400]),
                  const SizedBox(height: 12),
                  Text(
                    'No jobs posted yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }

          final jobs = snapshot.data!.docs.map((doc) {
            return JobModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
          }).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final job = jobs[index];
              return _buildManageJobCard(context, job);
            },
          );
        },
      ),
    );
  }

  Widget _buildManageJobCard(BuildContext context, JobModel job) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: job.isActive ? Colors.transparent : Colors.orange.shade300,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Company Logo
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F6F2),
                  borderRadius: BorderRadius.circular(12),
                  image: job.companyLogo.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(job.companyLogo),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: job.companyLogo.isEmpty
                    ? const Icon(Icons.business_rounded, color: Colors.black)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${job.companyName} • ${job.location}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: job.isActive ? Colors.green.shade50 : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: job.isActive ? Colors.green.shade300 : Colors.orange.shade300,
                  ),
                ),
                child: Text(
                  job.isActive ? 'Active' : 'Frozen',
                  style: TextStyle(
                    color: job.isActive ? Colors.green.shade700 : Colors.orange.shade800,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 8),

          // Job Metadata & Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.people_outline_rounded, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${job.applicantCount} Applicants',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(Icons.attach_money_rounded, size: 16, color: Colors.grey[600]),
                  Text(
                    job.salary,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              // 🎨 STYLED POPUP DROPDOWN MENU
              PopupMenuButton<String>(
                color: Colors.white,
                surfaceTintColor: Colors.white,
                elevation: 4,
                shadowColor: Colors.black.withValues(alpha: 0.15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                icon: const Icon(Icons.more_vert_rounded, color: Colors.black54),
                onSelected: (value) => _handleJobAction(context, value, job),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18, color: Colors.blue),
                        SizedBox(width: 10),
                        Text(
                          'Edit Job',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'freeze',
                    child: Row(
                      children: [
                        Icon(
                          job.isActive ? Icons.ac_unit_rounded : Icons.play_arrow_rounded,
                          size: 18,
                          color: job.isActive ? Colors.orange : Colors.green,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          job.isActive ? 'Freeze Job' : 'Unfreeze Job',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: job.isActive ? Colors.orange.shade900 : Colors.green.shade900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red),
                        SizedBox(width: 10),
                        Text(
                          'Delete Job',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- ⚡ BACKEND ACTIONS WITH FIRESTORE UPDATES ---
  void _handleJobAction(BuildContext context, String action, JobModel job) async {
    final firestore = FirebaseFirestore.instance;

    if (action == 'edit') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EditJobScreen(job: job),
        ),
      );
    } else if (action == 'freeze') {
      final newStatus = !job.isActive;
      try {
        await firestore.collection('jobs').doc(job.id).update({
          'isActive': newStatus,
        });

        Fluttertoast.showToast(
          msg: newStatus ? "Job activated successfully!" : "Job frozen! Candidates can no longer apply.",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: newStatus ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
          textColor: Colors.white,
          fontSize: 14.0,
        );
      } catch (e) {
        Fluttertoast.showToast(
          msg: "Failed to update status: $e",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: const Color(0xFFC62828),
          textColor: Colors.white,
        );
      }
    } else if (action == 'delete') {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Delete Job Post?'),
          content: const Text('Are you sure you want to remove this job permanently?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await firestore.collection('jobs').doc(job.id).delete();

                  Fluttertoast.showToast(
                    msg: "Job post deleted permanently.",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                    backgroundColor: const Color(0xFFC62828),
                    textColor: Colors.white,
                    fontSize: 14.0,
                  );
                } catch (e) {
                  Fluttertoast.showToast(
                    msg: "Error deleting job: $e",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                    backgroundColor: const Color(0xFFC62828),
                    textColor: Colors.white,
                  );
                }
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }
  }
}