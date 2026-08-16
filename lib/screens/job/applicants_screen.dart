import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:job_finder/screens/chat/chat_detail_screen.dart';

class ApplicantsScreen extends StatelessWidget {
  final String jobId;
  final String jobTitle;

  const ApplicantsScreen({
    super.key,
    required this.jobId,
    required this.jobTitle,
  });

  // 📄 Multi-Page PDF Resume Viewer
  Future<void> _openResume(BuildContext context, String rawUrl) async {
    if (rawUrl.trim().isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No resume link available.')),
        );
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open PDF preview: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Job Applicants',
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              jobTitle,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('applications')
              .where('jobId', isEqualTo: jobId)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Colors.black));
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.people_outline_rounded, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 12),
                    Text(
                      'No Applicants Yet',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Applications submitted by job seekers will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                    ),
                  ],
                ),
              );
            }

            final docs = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.all(20),
              physics: const BouncingScrollPhysics(),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final data = docs[index].data() as Map<String, dynamic>;
                final String applicantName = data['applicantName'] ?? 'Anonymous Candidate';
                final String applicantEmail = data['applicantEmail'] ?? 'No email provided';
                final String resumeUrl = data['resumeUrl'] ?? '';
                // 💬 Candidate ID for Chat
                final String applicantId = data['applicantId'] ?? data['userId'] ?? '';

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.black,
                        child: Text(
                          applicantName.isNotEmpty ? applicantName[0].toUpperCase() : 'A',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              applicantName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              applicantEmail,
                              style: TextStyle(color: Colors.grey[600], fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      
                      // 💬 CHAT BUTTON
                      if (applicantId.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.chat_bubble_outline_rounded, color: Colors.black),
                          tooltip: 'Message Candidate',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatDetailScreen(
                                  receiverId: applicantId,
                                  receiverName: applicantName,
                                ),
                              ),
                            );
                          },
                        ),

                      // 📄 RESUME BUTTON
                      if (resumeUrl.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.redAccent),
                          tooltip: 'View Resume',
                          onPressed: () => _openResume(context, resumeUrl),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}