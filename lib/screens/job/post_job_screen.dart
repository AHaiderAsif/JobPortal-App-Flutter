import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';

import 'package:job_finder/models/job_model.dart';
import 'package:job_finder/providers/auth_provider.dart';
import 'package:job_finder/providers/job_provider.dart';

class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers (Removed Company Name Controller)
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _salaryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _requirementsController = TextEditingController();

  // Dropdown Selections
  String _selectedJobType = 'Full-Time';
  String _selectedCategory = 'Development';

  final List<String> _jobTypes = ['Full-Time', 'Part-Time', 'Remote', 'Contract', 'Internship'];
  final List<String> _categories = [
    'Development',
    'UI/UX Design',
    'AI & Data',
    'Marketing',
    'Finance',
    'General'
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    _descriptionController.dispose();
    _requirementsController.dispose();
    super.dispose();
  }

  void _submitJob() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final jobProvider = Provider.of<JobProvider>(context, listen: false);
      final user = authProvider.userModel;

      // Default Company Details from Auth Model
      final String companyName = user?.name ?? 'Company';
      final String companyLogo = user?.profilePic ?? '';

      // Requirements split by newline
      List<String> reqs = _requirementsController.text
          .split('\n')
          .where((e) => e.trim().isNotEmpty)
          .toList();

      if (reqs.isEmpty) {
        reqs = [_requirementsController.text.trim()];
      }

      JobModel newJob = JobModel(
        id: '', // Generated dynamically in Firestore
        title: _titleController.text.trim(),
        companyName: companyName, // ⚡ Auto Assigned
        companyLogo: companyLogo, // ⚡ Auto Assigned
        location: _locationController.text.trim(),
        salary: _salaryController.text.trim(),
        jobType: _selectedJobType,
        category: _selectedCategory,
        description: _descriptionController.text.trim(),
        requirements: reqs,
        recruiterId: user?.uid ?? '',
        createdAt: DateTime.now(),
      );

      bool success = await jobProvider.postJob(newJob);

      if (success && mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final jobProvider = Provider.of<JobProvider>(context);
    final user = authProvider.userModel;

    final String defaultCompanyName = user?.name ?? 'Your Company';
    final String defaultCompanyLogo = user?.profilePic ?? '';

    final mediaQuery = MediaQuery.of(context);
    final bool isSmallScreen = mediaQuery.size.width < 400;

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
          'Post New Vacancy',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          physics: const BouncingScrollPhysics(),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🏢 AUTO COMPANY BANNER
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.black12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F6F2),
                          borderRadius: BorderRadius.circular(14),
                          image: defaultCompanyLogo.isNotEmpty
                              ? DecorationImage(
                                  image: NetworkImage(defaultCompanyLogo),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: defaultCompanyLogo.isEmpty
                            ? const Icon(Icons.business_rounded, color: Colors.black)
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              defaultCompanyName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Posting as Verified Employer',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Active',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                _buildSectionTitle('Job Overview 📝'),

                // Job Title
                _buildTextField(
                  controller: _titleController,
                  label: 'Job Title',
                  hint: 'e.g. Senior Flutter Engineer',
                  icon: Icons.work_outline_rounded,
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter job title' : null,
                ),

                const SizedBox(height: 16),

                // Location & Salary Row
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _locationController,
                        label: 'Location',
                        hint: 'Islamabad / Remote',
                        icon: Icons.location_on_outlined,
                        validator: (val) => val == null || val.trim().isEmpty ? 'Enter location' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTextField(
                        controller: _salaryController,
                        label: 'Salary',
                        hint: 'e.g. 150k PKR / mo',
                        icon: Icons.payments_outlined,
                        validator: (val) => val == null || val.trim().isEmpty ? 'Enter salary' : null,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Responsive Job Type & Category Dropdowns
                if (isSmallScreen) ...[
                  _buildDropdown(
                    label: 'Job Type',
                    value: _selectedJobType,
                    items: _jobTypes,
                    onChanged: (val) => setState(() => _selectedJobType = val!),
                  ),
                  const SizedBox(height: 16),
                  _buildDropdown(
                    label: 'Category',
                    value: _selectedCategory,
                    items: _categories,
                    onChanged: (val) => setState(() => _selectedCategory = val!),
                  ),
                ] else ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildDropdown(
                          label: 'Job Type',
                          value: _selectedJobType,
                          items: _jobTypes,
                          onChanged: (val) => setState(() => _selectedJobType = val!),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDropdown(
                          label: 'Category',
                          value: _selectedCategory,
                          items: _categories,
                          onChanged: (val) => setState(() => _selectedCategory = val!),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 24),
                _buildSectionTitle('Role Details 📄'),

                // Description
                _buildTextField(
                  controller: _descriptionController,
                  label: 'Job Description',
                  hint: 'Describe key responsibilities and expectations...',
                  icon: Icons.description_outlined,
                  maxLines: 4,
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter description' : null,
                ),

                const SizedBox(height: 16),

                // Requirements
                _buildTextField(
                  controller: _requirementsController,
                  label: 'Requirements (One per line)',
                  hint: '• 3+ years Flutter experience\n• Knowledge of Firebase\n• Clean Code Architecture',
                  icon: Icons.checklist_rounded,
                  maxLines: 4,
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter requirements' : null,
                ),

                const SizedBox(height: 32),

                // Submit Button
                Container(
                  width: double.infinity,
                  height: 54,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: jobProvider.isLoading ? null : _submitJob,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: jobProvider.isLoading
                        ? const SpinKitThreeBounce(color: Colors.white, size: 22)
                        : const Text(
                            'PUBLISH VACANCY',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        style: const TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[600], fontSize: 13),
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
          prefixIcon: Icon(icon, color: Colors.black54, size: 20),
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          canvasColor: Colors.white,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: DropdownButtonFormField<String>(
          value: value,
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(18),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.black),
          style: const TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(color: Colors.grey[600], fontSize: 12),
            border: InputBorder.none,
          ),
          items: items.map((e) {
            return DropdownMenuItem<String>(
              value: e,
              child: Text(
                e,
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}