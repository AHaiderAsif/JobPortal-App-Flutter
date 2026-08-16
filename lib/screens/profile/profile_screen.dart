import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:job_finder/screens/job/apply_job_screen.dart';
import 'package:provider/provider.dart';

import 'package:job_finder/providers/auth_provider.dart';
import 'package:job_finder/screens/auth/login_screen.dart';
import 'package:job_finder/screens/job/applicants_tracking_screen.dart';
import 'package:job_finder/screens/job/edit_company_info_screen.dart';
import 'package:job_finder/screens/job/manage_jobs_screen.dart';
import 'package:job_finder/screens/job/post_job_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // ---------------- EDIT PROFILE MODAL (Job Seeker Resume + Name Edit) ----------------
  void _showEditProfileDialog(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.userModel;
    final nameController = TextEditingController(text: user?.name ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final bool isRecruiter = user?.role.toLowerCase() == 'recruiter';
            final bool hasResume =
                user?.resumeUrl != null && user!.resumeUrl!.trim().isNotEmpty;

            return Padding(
              padding: EdgeInsets.only(
                top: 24,
                left: 24,
                right: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Edit Personal Details",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: nameController,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      labelText: "Full Name",
                      prefixIcon: const Icon(Icons.person_outline_rounded, color: Colors.black87),
                      filled: true,
                      fillColor: const Color(0xFFF7F7F9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Colors.black, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Integrated Resume Card (Job Seekers Only)
                  if (!isRecruiter) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: hasResume ? const Color(0xFFF0FDF4) : const Color(0xFFF7F7F9),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: hasResume ? Colors.green.withValues(alpha: 0.3) : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: hasResume
                                  ? Colors.green.withValues(alpha: 0.15)
                                  : Colors.redAccent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              hasResume ? Icons.task_alt_rounded : Icons.picture_as_pdf_rounded,
                              color: hasResume ? Colors.green[700] : Colors.redAccent,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hasResume ? "Resume Attached" : "No Resume Added",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: hasResume ? Colors.green[900] : Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "PDF / DOCX formats supported",
                                  style: TextStyle(color: Colors.grey[600], fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () async {
                              bool success = await authProvider.uploadAndSaveResume();
                              if (success) setModalState(() {});
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: const Icon(Icons.upload_file_rounded, size: 16),
                            label: Text(
                              hasResume ? "Change" : "Upload",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (nameController.text.trim().isNotEmpty) {
                          await authProvider.updateUserProfile(
                            name: nameController.text.trim(),
                            resumeUrl: user?.resumeUrl,
                          );
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        elevation: 4,
                        shadowColor: Colors.black26,
                      ),
                      child: const Text(
                        "SAVE CHANGES",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.userModel;

    final String name = user?.name ?? 'User Name';
    final String email = user?.email ?? '';
    final String role = user?.role ?? 'Job Seeker';
    final bool isRecruiter = role.toLowerCase() == 'recruiter';
    final String currentUserId = user?.uid ?? '';
    final bool hasResume = user?.resumeUrl != null && user!.resumeUrl!.trim().isNotEmpty;

    if (authProvider.isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F6F8),
        body: Center(child: SpinKitThreeBounce(color: Colors.black, size: 24)),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          // 🌟 HEADER SECTION (WITH LOGOUT & USER/COMPANY AVATAR)
          Stack(
            alignment: Alignment.topCenter,
            children: [
              Container(
                height: 240,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color.fromARGB(255, 40, 40, 43), Color.fromARGB(255, 17, 16, 16)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isRecruiter ? 'Employer Portal' : 'Candidate Profile',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.logout_rounded, color: Colors.white, size: 20),
                        ),
                        onPressed: () async {
                          await authProvider.logout();
                          if (context.mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => const LoginScreen()),
                              (route) => false,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // User / Company Info Card
              Padding(
                padding: const EdgeInsets.only(top: 100, left: 20, right: 20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: isRecruiter
                                    ? [const Color(0xFF8B5CF6), const Color(0xFF6D28D9)]
                                    : [const Color(0xFFFFD700), const Color(0xFFFFA500)],
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 42,
                              backgroundColor: Colors.black,
                              backgroundImage: (user?.profilePic != null && user!.profilePic!.isNotEmpty)
                                  ? NetworkImage(user.profilePic!)
                                  : null,
                              child: (user?.profilePic == null || user!.profilePic!.isEmpty)
                                  ? Text(
                                      name.isNotEmpty ? name[0].toUpperCase() : 'U',
                                      style: const TextStyle(
                                        fontSize: 34,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.black,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isRecruiter ? Icons.business_rounded : Icons.star_rounded,
                              color: isRecruiter ? Colors.purpleAccent : const Color(0xFFFFD700),
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                      const SizedBox(height: 12),

                      // Role Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isRecruiter ? Colors.purple.shade900 : Colors.black,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isRecruiter ? Icons.business_center_rounded : Icons.verified_rounded,
                              color: isRecruiter ? Colors.purpleAccent : const Color(0xFFFFD700),
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isRecruiter ? 'RECRUITER / EMPLOYER' : role.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 📊 DYNAMIC STATS ROW (REAL FIREBASE DATA FOR RECRUITER / CARDS FOR SEEKER)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: isRecruiter
                ? StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('jobs')
                        .where('recruiterId', isEqualTo: currentUserId)
                        .snapshots(),
                    builder: (context, snapshot) {
                      int postedCount = 0;
                      int activeCount = 0;
                      int totalApplicants = 0;

                      if (snapshot.hasData) {
                        postedCount = snapshot.data!.docs.length;
                        for (var doc in snapshot.data!.docs) {
                          final data = doc.data() as Map<String, dynamic>;
                          if (data['isActive'] == true) activeCount++;
                          totalApplicants += (data['applicantCount'] as int? ?? 0);
                        }
                      }

                      return Row(
                        children: [
                          _buildStatCard(
                            title: 'Jobs Posted',
                            value: '$postedCount',
                            icon: Icons.work_outline_rounded,
                            color: Colors.purple,
                          ),
                          const SizedBox(width: 10),
                          _buildStatCard(
                            title: 'Candidates',
                            value: '$totalApplicants',
                            icon: Icons.people_outline_rounded,
                            color: Colors.blueAccent,
                          ),
                          const SizedBox(width: 10),
                          _buildStatCard(
                            title: 'Active Jobs',
                            value: '$activeCount',
                            icon: Icons.check_circle_outline_rounded,
                            color: Colors.green[700]!,
                          ),
                        ],
                      );
                    },
                  )
                : Row(
                    children: [
                      _buildStatCard(
                        title: "Resume Status",
                        value: hasResume ? "Active" : "Missing",
                        icon: Icons.description_outlined,
                        color: hasResume ? Colors.green[700]! : Colors.orangeAccent,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        title: "Account Safety",
                        value: "Protected",
                        icon: Icons.shield_outlined,
                        color: Colors.blueAccent,
                      ),
                    ],
                  ),
          ),

          const SizedBox(height: 28),

          // ⚙️ MAIN OPTIONS LIST
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRecruiter ? "EMPLOYER MANAGEMENT" : "ACCOUNT MANAGEMENT",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black45,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 14),

                // 💼 --- ALL RECRUITER SPECIFIC TILES ---
                if (isRecruiter) ...[
                  _buildOptionCard(
                    icon: Icons.add_circle_outline_rounded,
                    title: 'Post New Job',
                    subtitle: 'Create a new job listing for candidates',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const PostJobScreen()),
                      );
                    },
                  ),
                  _buildOptionCard(
                    icon: Icons.people_outline_rounded,
                    title: 'Track Applicants',
                    subtitle: 'Review candidates & PDF resumes',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ApplicantsTrackingScreen()),
                      );
                    },
                  ),
                  _buildOptionCard(
                    icon: Icons.business_outlined,
                    title: 'Edit Company Info',
                    subtitle: 'Update Company Name, Logo & Bio',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EditCompanyInfoScreen()),
                      );
                    },
                  ),
                  _buildOptionCard(
                    icon: Icons.manage_search_rounded,
                    title: 'Manage Posted Jobs',
                    subtitle: 'Edit, Freeze or Delete your job posts',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ManageJobsScreen()),
                      );
                    },
                  ),
                ],

                // 👤 --- ALL JOB SEEKER SPECIFIC TILES ---
                if (!isRecruiter) ...[
                  _buildOptionCard(
                    icon: Icons.person_outline_rounded,
                    title: "Edit Personal Details",
                    subtitle: "Manage full name and resume file",
                    badgeText: hasResume ? "CV Attached" : null,
                    onTap: () => _showEditProfileDialog(context),
                  ),
                  _buildOptionCard(
                    icon: Icons.work_history_outlined,
                    title: "My Applied Jobs",
                    subtitle: "Track live status of your applications",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AppliedJobsScreen()),
                      );
                    },
                  ),
                  _buildOptionCard(
                    icon: Icons.picture_as_pdf_outlined,
                    title: 'My Resume',
                    subtitle: hasResume ? 'PDF attached & ready' : 'No resume uploaded yet',
                    onTap: () => _showEditProfileDialog(context),
                  ),
                ],

                // 🔒 COMMON OPTIONS (Reset Password & Logout)
                _buildOptionCard(
                  icon: Icons.lock_outline_rounded,
                  title: "Reset Password",
                  subtitle: "Receive a secure reset link via email",
                  onTap: () {
                    if (user?.email != null) {
                      authProvider.resetPassword(user!.email);
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 120), // Navigation Bar Safe Space
        ],
      ),
    );
  }

  // 📈 STAT CARD WIDGET
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey[600], fontSize: 11, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  // ⚙️ OPTION CARD WIDGET
  Widget _buildOptionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    String? badgeText,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F6F8),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: Colors.black, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          if (badgeText != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                badgeText,
                                style: TextStyle(
                                  color: Colors.green[800],
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.black38),
              ],
            ),
          ),
        ),
      ),
    );
  }
}