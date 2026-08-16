import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'package:job_finder/providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;

  File? _selectedPdfFile;
  String? _pdfFileName;
  String? _uploadedPdfUrl;

  bool _isUploading = false;
  bool _isSaving = false;

  final String _cloudinaryCloudName = 't1yvnlyg';
  final String _cloudinaryUploadPreset = 'job_finder_preset';

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).userModel;
    _nameController = TextEditingController(text: user?.name ?? '');
    _uploadedPdfUrl = user?.resumeUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // 📄 PDF File Picker (Stable file_picker API)
Future<void> _pickPdf() async {
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.isNotEmpty) {
        final PlatformFile file = result.files.first;
        if (file.path != null) {
          setState(() {
            _selectedPdfFile = File(file.path!);
            _pdfFileName = file.name;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking PDF file: $e')),
        );
      }
    }
  }
  // ☁️ Upload PDF to Cloudinary as RAW Resource Type
  Future<String?> _uploadPdfToCloudinary(File file) async {
    setState(() => _isUploading = true);

    try {
      final url = Uri.parse('https://api.cloudinary.com/v1_1/$_cloudinaryCloudName/raw/upload');

      var request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = _cloudinaryUploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', file.path));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var jsonResponse = jsonDecode(responseData);

      setState(() => _isUploading = false);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonResponse['secure_url'];
      } else {
        throw Exception(jsonResponse['error']?['message'] ?? 'Cloudinary upload failed');
      }
    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF Upload Failed: $e')),
        );
      }
      return null;
    }
  }

  // 💾 Save Profile Changes
  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      String? resumeUrl = _uploadedPdfUrl;

      if (_selectedPdfFile != null) {
        resumeUrl = await _uploadPdfToCloudinary(_selectedPdfFile!);
        if (resumeUrl == null) {
          setState(() => _isSaving = false);
          return;
        }
      }

      bool success = await authProvider.updateUserProfile(
        name: _nameController.text.trim(),
        resumeUrl: resumeUrl,
      );

      setState(() => _isSaving = false);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.black,
          ),
        );
        Navigator.pop(context);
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
        title: const Text(
          'Edit Personal Details',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          physics: const BouncingScrollPhysics(),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Full Name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: TextFormField(
                    controller: _nameController,
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter name' : null,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person_outline_rounded, color: Colors.grey),
                      hintText: 'Enter your name',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                const Text('Default Resume (PDF)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickPdf,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey[300]!, style: BorderStyle.solid),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _selectedPdfFile != null || (_uploadedPdfUrl != null && _uploadedPdfUrl!.isNotEmpty)
                              ? Icons.picture_as_pdf_rounded
                              : Icons.cloud_upload_outlined,
                          size: 40,
                          color: _selectedPdfFile != null ? Colors.redAccent : Colors.black,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _pdfFileName ??
                              ((_uploadedPdfUrl != null && _uploadedPdfUrl!.isNotEmpty)
                                  ? 'Current Resume Attached'
                                  : 'Tap to select PDF Resume'),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Max file size 5MB • PDF format only',
                          style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 36),

                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ElevatedButton(
                    onPressed: (_isSaving || _isUploading) ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    child: (_isSaving || _isUploading)
                        ? const SpinKitThreeBounce(color: Colors.white, size: 22)
                        : const Text(
                            'SAVE CHANGES',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}