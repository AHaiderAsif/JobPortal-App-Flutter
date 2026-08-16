import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:job_finder/models/job_model.dart';

class EditJobScreen extends StatefulWidget {
  final JobModel job;

  const EditJobScreen({super.key, required this.job});

  @override
  State<EditJobScreen> createState() => _EditJobScreenState();
}

class _EditJobScreenState extends State<EditJobScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _companyNameController;
  late TextEditingController _companyLogoController;
  late TextEditingController _locationController;
  late TextEditingController _salaryController;
  late TextEditingController _descriptionController;

  final TextEditingController _requirementInputController = TextEditingController();
  final TextEditingController _skillInputController = TextEditingController();

  late String _selectedJobType;
  late String _selectedExperience;
  late String _selectedCategory;
  late bool _isActive;

  late List<String> _requirements;
  late List<String> _skills;
  bool _isLoading = false;

  final List<String> _jobTypes = ['Full-Time', 'Part-Time', 'Remote', 'Contract', 'Internship'];
  final List<String> _experienceLevels = ['Entry', 'Mid', 'Senior', 'Lead'];
  final List<String> _categories = [
    'General',
    'Software Development',
    'UI/UX Design',
    'Data Science',
    'Marketing',
    'Finance',
    'Customer Support'
  ];

  @override
  void initState() {
    super.initState();
    // Populate form with existing job details
    _titleController = TextEditingController(text: widget.job.title);
    _companyNameController = TextEditingController(text: widget.job.companyName);
    _companyLogoController = TextEditingController(text: widget.job.companyLogo);
    _locationController = TextEditingController(text: widget.job.location);
    _salaryController = TextEditingController(text: widget.job.salary);
    _descriptionController = TextEditingController(text: widget.job.description);

    _selectedJobType = _jobTypes.contains(widget.job.jobType) ? widget.job.jobType : _jobTypes.first;
    _selectedExperience = _experienceLevels.contains(widget.job.experienceLevel) ? widget.job.experienceLevel : _experienceLevels.first;
    _selectedCategory = _categories.contains(widget.job.category) ? widget.job.category : _categories.first;
    _isActive = widget.job.isActive;

    _requirements = List<String>.from(widget.job.requirements);
    _skills = List<String>.from(widget.job.skills);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _companyNameController.dispose();
    _companyLogoController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    _descriptionController.dispose();
    _requirementInputController.dispose();
    _skillInputController.dispose();
    super.dispose();
  }

  // --- FIREBASE UPDATE FUNCTION ---
  Future<void> _updateJobInFirestore() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final updatedData = {
        'title': _titleController.text.trim(),
        'companyName': _companyNameController.text.trim(),
        'companyLogo': _companyLogoController.text.trim(),
        'location': _locationController.text.trim(),
        'salary': _salaryController.text.trim(),
        'description': _descriptionController.text.trim(),
        'jobType': _selectedJobType,
        'experienceLevel': _selectedExperience,
        'category': _selectedCategory,
        'isActive': _isActive,
        'requirements': _requirements,
        'skills': _skills,
      };

      await FirebaseFirestore.instance
          .collection('jobs')
          .doc(widget.job.id)
          .update(updatedData);

      Fluttertoast.showToast(
        msg: "Job post updated successfully!",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: const Color(0xFF2E7D32),
        textColor: Colors.white,
      );

      if (mounted) Navigator.pop(context);
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Failed to update job: $e",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: const Color(0xFFC62828),
        textColor: Colors.white,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
          'Edit Job Details',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Basic Information'),
              _buildInputField(
                controller: _titleController,
                label: 'Job Title',
                icon: Icons.work_outline_rounded,
                validator: (val) => val == null || val.isEmpty ? 'Enter job title' : null,
              ),
              _buildInputField(
                controller: _companyNameController,
                label: 'Company Name',
                icon: Icons.business_rounded,
                validator: (val) => val == null || val.isEmpty ? 'Enter company name' : null,
              ),
              _buildInputField(
                controller: _companyLogoController,
                label: 'Company Logo Image URL',
                icon: Icons.image_outlined,
              ),
              _buildInputField(
                controller: _locationController,
                label: 'Location (e.g. Islamabad, Remote)',
                icon: Icons.location_on_outlined,
                validator: (val) => val == null || val.isEmpty ? 'Enter location' : null,
              ),
              _buildInputField(
                controller: _salaryController,
                label: 'Salary (e.g. \$80k - \$100k / month)',
                icon: Icons.attach_money_rounded,
                validator: (val) => val == null || val.isEmpty ? 'Enter salary' : null,
              ),

              const SizedBox(height: 16),
              _buildSectionTitle('Category & Type'),
              
              // Job Type & Experience Dropdowns
              Row(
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
                      label: 'Experience',
                      value: _selectedExperience,
                      items: _experienceLevels,
                      onChanged: (val) => setState(() => _selectedExperience = val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                label: 'Category',
                value: _selectedCategory,
                items: _categories,
                onChanged: (val) => setState(() => _selectedCategory = val!),
              ),

              const SizedBox(height: 20),
              // Status Switch Toggle
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SwitchListTile(
                  title: const Text(
                    'Job Active Status',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  subtitle: Text(
                    _isActive ? 'Visible to candidates' : 'Frozen / Hidden from candidates',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  value: _isActive,
                  activeColor: Colors.green,
                  onChanged: (val) => setState(() => _isActive = val),
                ),
              ),

              const SizedBox(height: 20),
              _buildSectionTitle('Job Description'),
              _buildInputField(
                controller: _descriptionController,
                label: 'Description & Responsibilities',
                icon: Icons.description_outlined,
                maxLines: 4,
                validator: (val) => val == null || val.isEmpty ? 'Enter job description' : null,
              ),

              const SizedBox(height: 16),
              _buildSectionTitle('Required Skills'),
              _buildTagInputSection(
                inputController: _skillInputController,
                hintText: 'Add a skill (e.g. Flutter, Firebase)',
                items: _skills,
                onAdd: (val) {
                  if (val.isNotEmpty && !_skills.contains(val)) {
                    setState(() => _skills.add(val));
                    _skillInputController.clear();
                  }
                },
                onRemove: (item) => setState(() => _skills.remove(item)),
              ),

              const SizedBox(height: 16),
              _buildSectionTitle('Requirements'),
              _buildTagInputSection(
                inputController: _requirementInputController,
                hintText: 'Add requirement (e.g. 2+ years experience)',
                items: _requirements,
                onAdd: (val) {
                  if (val.isNotEmpty && !_requirements.contains(val)) {
                    setState(() => _requirements.add(val));
                    _requirementInputController.clear();
                  }
                },
                onRemove: (item) => setState(() => _requirements.remove(item)),
              ),

              const SizedBox(height: 30),

              // Save Changes Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _updateJobInFirestore,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Save Changes',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // --- UI HELPER COMPONENTS ---

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 4.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.black54, size: 20),
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[600], fontSize: 13),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 14)))).toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[600], fontSize: 12),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildTagInputSection({
    required TextEditingController inputController,
    required String hintText,
    required List<String> items,
    required void Function(String) onAdd,
    required void Function(String) onRemove,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TextField(
                  controller: inputController,
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: () => onAdd(inputController.text.trim()),
              icon: const Icon(Icons.add_rounded),
              style: IconButton.styleFrom(backgroundColor: Colors.black),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: items.map((item) {
            return Chip(
              label: Text(item, style: const TextStyle(fontSize: 12)),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              deleteIcon: const Icon(Icons.close_rounded, size: 16, color: Colors.red),
              onDeleted: () => onRemove(item),
            );
          }).toList(),
        ),
      ],
    );
  }
}