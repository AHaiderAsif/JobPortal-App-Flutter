import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:job_finder/providers/auth_provider.dart';
import 'package:job_finder/screens/chat/chat_detail_screen.dart';

class ApplicantsTrackingScreen extends StatefulWidget {
  const ApplicantsTrackingScreen({super.key});

  @override
  State<ApplicantsTrackingScreen> createState() => _ApplicantsTrackingScreenState();
}

class _ApplicantsTrackingScreenState extends State<ApplicantsTrackingScreen> {
  String? _expandedJobId;

  // 📄 MULTI-PAGE PDF RESUME VIEWER
  Future<void> _openResume(BuildContext context, String rawUrl) async {
    if (rawUrl.trim().isEmpty) {
      if (context.mounted) {
        Fluttertoast.showToast(msg: 'No resume link available.');
      }
      return;
    }

    try {
      String cleanUrl = rawUrl.trim();

      if (!cleanUrl.startsWith('http://') && !cleanUrl.startsWith('https://')) {
        cleanUrl = 'https://$cleanUrl';
      }

      final String viewerUrl =
          'https://docs.google.com/gview?embedded=true&url=${Uri.encodeComponent(cleanUrl)}';

      final Uri targetUri = Uri.parse(viewerUrl);

      if (await canLaunchUrl(targetUri)) {
        await launchUrl(targetUri, mode: LaunchMode.externalApplication);
      } else {
        final Uri rawUri = Uri.parse(cleanUrl);
        await launchUrl(rawUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (context.mounted) {
        Fluttertoast.showToast(msg: 'Could not open PDF preview: $e');
      }
    }
  }

  // Real-time Candidate Status Update in Firestore
  Future<void> _updateApplicantStatus(String applicationId, String newStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection('applications')
          .doc(applicationId)
          .update({'status': newStatus});

      Fluttertoast.showToast(
        msg: "Status updated to $newStatus",
        backgroundColor: const Color(0xFF2E7D32),
        textColor: Colors.white,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Failed to update status: $e",
        backgroundColor: const Color(0xFFC62828),
        textColor: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = Provider.of<AuthProvider>(context, listen: false).userModel?.uid ?? '';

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
          'Track Applicants',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('jobs')
            .where('recruiterId', isEqualTo: currentUserId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: SpinKitFadingCircle(color: Colors.black, size: 40),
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

          final jobsDocs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            itemCount: jobsDocs.length,
            itemBuilder: (context, index) {
              final jobDoc = jobsDocs[index];
              final jobData = jobDoc.data() as Map<String, dynamic>;
              final String jobId = jobDoc.id;
              final bool isExpanded = _expandedJobId == jobId;

              return _buildJobAccordionCard(
                jobId: jobId,
                jobTitle: jobData['title'] ?? 'Untitled Job',
                applicantCount: jobData['applicantCount'] as int? ?? 0,
                isExpanded: isExpanded,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildJobAccordionCard({
    required String jobId,
    required String jobTitle,
    required int applicantCount,
    required bool isExpanded,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedJobId = null;
                } else {
                  _expandedJobId = jobId;
                }
              });
            },
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isExpanded ? Colors.black : const Color(0xFFF8F6F2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.work_outline_rounded,
                      size: 20,
                      color: isExpanded ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          jobTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$applicantCount Applicants Applied',
                          style: TextStyle(
                            fontSize: 12,
                            color: isExpanded ? Colors.black87 : Colors.grey[600],
                            fontWeight: isExpanded ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: isExpanded ? Colors.black : Colors.grey[600],
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1),
            Container(
              color: const Color(0xFFFAFAFA),
              padding: const EdgeInsets.all(12),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('applications')
                    .where('jobId', isEqualTo: jobId)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: SpinKitThreeBounce(color: Colors.black, size: 20),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'No candidates have applied to this job yet.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                    );
                  }

                  final applications = snapshot.data!.docs;

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: applications.length,
                    itemBuilder: (context, index) {
                      final appDoc = applications[index];
                      final appData = appDoc.data() as Map<String, dynamic>;

                      return _buildApplicantCard(
                        applicationId: appDoc.id,
                        name: appData['applicantName'] ?? 'Candidate',
                        email: appData['applicantEmail'] ?? 'No email',
                        resumeUrl: appData['resumeUrl'] ?? '',
                        currentStatus: appData['status'] ?? 'Pending',
                        applicantId: appData['applicantId'] ?? appData['userId'] ?? '',
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildApplicantCard({
    required String applicationId,
    required String name,
    required String email,
    required String resumeUrl,
    required String currentStatus,
    required String applicantId,
  }) {
    Color statusColor;
    switch (currentStatus.toLowerCase()) {
      case 'shortlisted':
        statusColor = Colors.green.shade700;
        break;
      case 'interview':
        statusColor = Colors.purple.shade700;
        break;
      case 'rejected':
        statusColor = Colors.red.shade700;
        break;
      default:
        statusColor = Colors.orange.shade800;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFFF8F6F2),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'C',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 13),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(
                      email,
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  currentStatus,
                  style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  // 📄 View Resume Button
                  OutlinedButton.icon(
                    onPressed: () => _openResume(context, resumeUrl),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 15, color: Colors.red),
                    label: const Text(
                      'View Resume',
                      style: TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.black12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                  ),

                  const SizedBox(width: 6),

                  // 💬 Message Candidate Button
                  if (applicantId.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.chat_bubble_outline_rounded, color: Colors.black, size: 20),
                      tooltip: 'Message Candidate',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatDetailScreen(
                              receiverId: applicantId,
                              receiverName: name,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),

              // ⚡ Status Action Dropdown
              PopupMenuButton<String>(
                color: Colors.white,
                surfaceTintColor: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onSelected: (newStatus) => _updateApplicantStatus(applicationId, newStatus),
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'Pending', child: Text('Pending', style: TextStyle(fontSize: 13))),
                  const PopupMenuItem(value: 'Shortlisted', child: Text('Shortlisted', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13))),
                  const PopupMenuItem(value: 'Interview', child: Text('Interview', style: TextStyle(color: Colors.purple, fontWeight: FontWeight.bold, fontSize: 13))),
                  const PopupMenuItem(value: 'Rejected', child: Text('Rejected', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13))),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Text('Action', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      SizedBox(width: 2),
                      Icon(Icons.arrow_drop_down, color: Colors.white, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}