import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';

import 'package:job_finder/providers/auth_provider.dart';
import 'package:job_finder/providers/job_provider.dart';

class JobDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> jobData;

  const JobDetailsScreen({super.key, required this.jobData});

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  bool _isApplying = false;

  void _handleApply() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    final user = authProvider.userModel;

    if (user == null) return;

    // 1. Check if user has a CV saved in Profile
    if (user.resumeUrl == null || user.resumeUrl!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload your CV in your Profile before applying.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isApplying = true);

    bool success = await jobProvider.applyToJob(
      jobId: widget.jobData['id'] ?? '',
      userModel: user,
    );

    setState(() => _isApplying = false);

    if (success && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.userModel;

    final job = widget.jobData;
    final List requirements = job['requirements'] is List ? job['requirements'] : [];

    final bool isRecruiter = user?.role == 'Recruiter';
    final bool isPostOwner = (user != null && job['recruiterId'] == user.uid);
    final bool canApply = !isRecruiter && !isPostOwner;

    final mediaQuery = MediaQuery.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text('Job Details', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Responsive Company Header Box
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: Colors.black12,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: Text(
                                (job['companyName'] ?? job['company'] ?? 'C')[0].toUpperCase(),
                                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text(
                              job['title'] ?? 'Job Title',
                              style: TextStyle(
                                fontSize: mediaQuery.size.width < 360 ? 18 : 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${job['companyName'] ?? job['company']} • ${job['location']}',
                            style: TextStyle(color: Colors.grey[600], fontSize: 14),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Responsive Wrap Badges
                    Center(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          _buildBadge(Icons.work_outline_rounded, job['jobType'] ?? 'Full-Time'),
                          _buildBadge(Icons.payments_outlined, job['salary'] ?? '\$100k'),
                          _buildBadge(Icons.category_outlined, job['category'] ?? 'General'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Description Section
                    const Text('Job Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                    const SizedBox(height: 8),
                    Text(
                      job['description'] ?? 'No description provided.',
                      style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.5),
                    ),

                    const SizedBox(height: 24),

                    // Requirements Section
                    if (requirements.isNotEmpty) ...[
                      const Text('Requirements', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                      const SizedBox(height: 8),
                      ...requirements.map((req) => Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Expanded(
                                  child: Text(
                                    req.toString(),
                                    style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.4),
                                  ),
                                ),
                              ],
                            ),
                          )),
                    ],

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Bottom Action Bar with Real-time "Already Applied" Check
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: canApply
                      ? FutureBuilder<QuerySnapshot>(
                          future: FirebaseFirestore.instance
                              .collection('applications')
                              .where('jobId', isEqualTo: job['id'] ?? '')
                              .where('applicantId', isEqualTo: user?.uid ?? '')
                              .get(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return ElevatedButton(
                                onPressed: null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                child: const SpinKitThreeBounce(color: Colors.white, size: 20),
                              );
                            }

                            final bool hasAlreadyApplied =
                                snapshot.hasData && snapshot.data!.docs.isNotEmpty;

                            return ElevatedButton(
                              onPressed: (hasAlreadyApplied || _isApplying) ? null : _handleApply,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: hasAlreadyApplied ? Colors.grey[400] : Colors.black,
                                disabledBackgroundColor: hasAlreadyApplied ? Colors.grey[400] : Colors.grey[300],
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: _isApplying
                                  ? const SpinKitThreeBounce(color: Colors.white, size: 22)
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        if (hasAlreadyApplied) ...[
                                          const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                          const SizedBox(width: 8),
                                        ],
                                        Text(
                                          hasAlreadyApplied ? 'ALREADY APPLIED' : 'APPLY WITH PROFILE CV',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                            );
                          },
                        )
                      : Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.info_outline_rounded, color: Colors.grey[700], size: 20),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  isPostOwner ? 'You posted this job' : 'Recruiters cannot apply to jobs',
                                  style: TextStyle(
                                    color: Colors.grey[800],
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.black),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black),
          ),
        ],
      ),
    );
  }
}