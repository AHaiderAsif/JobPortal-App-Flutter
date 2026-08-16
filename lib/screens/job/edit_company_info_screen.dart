import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart'; // 👈 Imported SpinKit
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';

import 'package:job_finder/providers/auth_provider.dart';
import 'package:job_finder/services/storage_service.dart';

class EditCompanyInfoScreen extends StatefulWidget {
  const EditCompanyInfoScreen({super.key});

  @override
  State<EditCompanyInfoScreen> createState() => _EditCompanyInfoScreenState();
}

class _EditCompanyInfoScreenState extends State<EditCompanyInfoScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _companyNameController;
  late TextEditingController _companyBioController;

  XFile? _selectedImageFile;
  String? _currentLogoUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).userModel;

    _companyNameController = TextEditingController(text: user?.name ?? '');
    _companyBioController = TextEditingController(text: '');
    _currentLogoUrl = user?.profilePic;

    _fetchExistingCompanyBio(user?.uid ?? '');
  }

  Future<void> _fetchExistingCompanyBio(String uid) async {
    if (uid.isEmpty) return;
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists && doc.data()!.containsKey('bio')) {
        setState(() {
          _companyBioController.text = doc.data()!['bio'] ?? '';
        });
      }
    } catch (_) {}
  }

  // 🖼️ StorageService.pickImage() se logo select karna
  Future<void> _pickImage() async {
    final image = await StorageService.pickImage();
    if (image != null) {
      setState(() {
        _selectedImageFile = image;
      });
    }
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _companyBioController.dispose();
    super.dispose();
  }

  // ⚡ Cloudinary Upload & Firestore Update
  Future<void> _saveCompanyInfo() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.userModel;

    if (user == null) {
      Fluttertoast.showToast(msg: "User not logged in!");
      setState(() => _isLoading = false);
      return;
    }

    try {
      String finalLogoUrl = _currentLogoUrl ?? '';

      // Selected image ko Cloudinary par upload karna
      if (_selectedImageFile != null) {
        final uploadedUrl = await StorageService.uploadToCloudinary(_selectedImageFile!);

        if (uploadedUrl != null) {
          finalLogoUrl = uploadedUrl;
        } else {
          Fluttertoast.showToast(msg: "Image upload failed. Try again.");
          setState(() => _isLoading = false);
          return;
        }
      }

      final updatedData = {
        'name': _companyNameController.text.trim(),
        'profilePic': finalLogoUrl,
        'bio': _companyBioController.text.trim(),
      };

      // 1. Firestore Document Update
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update(updatedData);

      // 2. AuthProvider Local State Update
      authProvider.setUserModel(
        user.copyWith(
          name: _companyNameController.text.trim(),
          profilePic: finalLogoUrl,
        ),
      );

      Fluttertoast.showToast(
        msg: "Company info updated successfully!",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: const Color(0xFF2E7D32),
        textColor: Colors.white,
      );

      if (mounted) Navigator.pop(context);
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Failed to update info: $e",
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
          'Edit Company Info',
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
              // Avatar Image Picker
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickImage,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black12, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: _selectedImageFile != null
                                  ? FutureBuilder<Object>(
                                      future: _selectedImageFile!.readAsBytes(),
                                      builder: (context, snapshot) {
                                        if (snapshot.hasData) {
                                          return Image.memory(
                                            snapshot.data as dynamic,
                                            fit: BoxFit.cover,
                                          );
                                        }
                                        // 🌀 SPINKIT LOADING FOR IMAGE READ
                                        return const SpinKitThreeBounce(
                                          color: Colors.black,
                                          size: 20.0,
                                        );
                                      },
                                    )
                                  : (_currentLogoUrl != null && _currentLogoUrl!.isNotEmpty)
                                      ? Image.network(
                                          _currentLogoUrl!,
                                          fit: BoxFit.cover,
                                        )
                                      : const Icon(Icons.business_rounded, size: 45, color: Colors.black54),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.black,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Tap to select company logo',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Company Name Field
              _buildSectionTitle('Company Name'),
              _buildInputField(
                controller: _companyNameController,
                label: 'Enter Company Name',
                icon: Icons.business_center_rounded,
                validator: (val) => val == null || val.trim().isEmpty ? 'Company name is required' : null,
              ),

              const SizedBox(height: 16),

              // Company Bio / About Us Field
              _buildSectionTitle('Company Bio / About Us'),
              _buildInputField(
                controller: _companyBioController,
                label: 'Describe company vision, culture, and mission...',
                icon: Icons.info_outline_rounded,
                maxLines: 5,
              ),

              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveCompanyInfo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isLoading
                      // 🌀 SPINKIT LOADING FOR SAVE BUTTON
                      ? const SpinKitThreeBounce(
                          color: Colors.white,
                          size: 22.0,
                        )
                      : const Text(
                          'Save Company Info',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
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
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.black54, size: 20),
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[500], fontSize: 13),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }
}