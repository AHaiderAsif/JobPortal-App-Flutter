import 'dart:convert';
import 'package:file_selector/file_selector.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class StorageService {
  // Cloudinary Details
  static const String _cloudName = "t1yvnlyg";
  static const String _uploadPreset = "ml_default";

  // 📄 PDF RESUME OPENER
  static Future<void> openResumeUrl(String rawUrl) async {
    if (rawUrl.trim().isEmpty) {
      Fluttertoast.showToast(msg: "No resume attached.");
      return;
    }

    try {
      String formattedUrl = rawUrl.trim();

      if (formattedUrl.contains('cloudinary.com')) {
        if (!formattedUrl.contains('/fl_inline/')) {
          formattedUrl = formattedUrl.replaceFirst('/upload/', '/upload/fl_inline/');
        }
      }

      final Uri uri = Uri.parse(formattedUrl);

      bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        Fluttertoast.showToast(msg: "Could not open PDF viewer.");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Failed to open PDF resume: $e");
    }
  }

  // 1. PDF Resume Select
  static Future<XFile?> pickResumePDF() async {
    try {
      const XTypeGroup pdfTypeGroup = XTypeGroup(
        label: 'PDFs',
        extensions: <String>['pdf', 'doc', 'docx'],
      );
      return await openFile(acceptedTypeGroups: <XTypeGroup>[pdfTypeGroup]);
    } catch (e) {
      print("Error picking PDF: $e");
      return null;
    }
  }

  // 2. Image Select
  static Future<XFile?> pickImage() async {
    try {
      const XTypeGroup imageTypeGroup = XTypeGroup(
        label: 'Images',
        extensions: <String>['jpg', 'jpeg', 'png', 'webp'],
      );
      return await openFile(acceptedTypeGroups: <XTypeGroup>[imageTypeGroup]);
    } catch (e) {
      print("Error picking image: $e");
      return null;
    }
  }

  // 3. Upload Method (Handles both Images & PDFs)
  static Future<String?> uploadToCloudinary(XFile file) async {
    try {
      final isPdf = file.name.toLowerCase().endsWith('.pdf') || 
                    file.name.toLowerCase().endsWith('.doc') || 
                    file.name.toLowerCase().endsWith('.docx');
                    
      final resourceType = isPdf ? 'raw' : 'auto';

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/$resourceType/upload'),
      );

      request.fields['upload_preset'] = _uploadPreset;

      var bytes = await file.readAsBytes();
      var multipartFile = http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: file.name,
      );

      request.files.add(multipartFile);

      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await response.stream.toBytes();
        var responseString = String.fromCharCodes(responseData);
        var jsonMap = jsonDecode(responseString);

        String secureUrl = jsonMap['secure_url'] ?? '';

        if (isPdf && secureUrl.isNotEmpty) {
          if (!secureUrl.contains('/fl_inline/')) {
            secureUrl = secureUrl.replaceFirst('/upload/', '/upload/fl_inline/');
          }
        }

        return secureUrl;
      } else {
        print("Cloudinary Failed (${response.statusCode}): ${await response.stream.bytesToString()}");
      }
    } catch (e) {
      print("Upload Exception: $e");
    }
    return null;
  }

  // Alias helper for direct resume uploads
  static Future<String?> uploadResumeToCloudinary(XFile file) async {
    return await uploadToCloudinary(file);
  }
}