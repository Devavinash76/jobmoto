// lib/features/chat_bot/presentation/widgets/resume_upload_widget.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants.dart';
import '../../../../core/theme/app_theme.dart';

class ResumeUploadWidget extends StatefulWidget {
  final VoidCallback? onUploaded;
  const ResumeUploadWidget({super.key, this.onUploaded});

  @override
  State<ResumeUploadWidget> createState() => _ResumeUploadWidgetState();
}

class _ResumeUploadWidgetState extends State<ResumeUploadWidget> {
  double? _progress;
  String? _fileName;
  bool _done = false;
  String? _error;

  Future<void> _pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    setState(() {
      _fileName = file.name;
      _progress = 0;
      _error = null;
      _done = false;
    });
    await _upload(file);
  }

  Future<void> _upload(PlatformFile file) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.tokenKey);
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(AppConstants.resumeUploadUrl),
      );
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      if (file.bytes != null) {
        request.files.add(http.MultipartFile.fromBytes(
          'resume',
          file.bytes!,
          filename: file.name,
        ));
      } else if (file.path != null) {
        request.files.add(
            await http.MultipartFile.fromPath('resume', file.path!));
      }
      // Simulate progress since http package doesn't support progress
      for (int i = 10; i <= 90; i += 10) {
        await Future.delayed(const Duration(milliseconds: 100));
        if (mounted) setState(() => _progress = i / 100);
      }
      final res = await request.send();
      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) setState(() { _progress = 1.0; _done = true; });
        await Future.delayed(const Duration(milliseconds: 500));
        widget.onUploaded?.call();
      } else {
        if (mounted) setState(() { _error = 'Upload failed (${res.statusCode})'; _progress = null; });
      }
    } catch (e) {
      if (mounted) setState(() { _error = 'Upload error: $e'; _progress = null; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _progress == null && !_done ? _pick : null,
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(
            color: _done
                ? AppColors.success
                : _error != null
                    ? AppColors.error
                    : AppColors.border,
            width: 1.5,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              _done
                  ? Icons.check_circle_rounded
                  : _error != null
                      ? Icons.error_outline_rounded
                      : Icons.attach_file_rounded,
              size: 32,
              color: _done
                  ? AppColors.success
                  : _error != null
                      ? AppColors.error
                      : AppColors.primary,
            ),
            const SizedBox(height: 6),
            Text(
              _done
                  ? '✅ Resume uploaded!'
                  : _error != null
                      ? _error!
                      : _fileName != null
                          ? _fileName!
                          : 'Upload your resume',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _done
                    ? AppColors.success
                    : _error != null
                        ? AppColors.error
                        : AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            if (_fileName == null && !_done) ...[
              const SizedBox(height: 2),
              const Text(
                'PDF, DOC, DOCX • tap to browse',
                style: TextStyle(
                    fontSize: 11, color: AppColors.textTertiary),
              ),
            ],
            if (_progress != null) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _progress,
                  backgroundColor: AppColors.border,
                  color: AppColors.primary,
                  minHeight: 4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _done
                    ? 'Done!'
                    : '${(_progress! * 100).round()}% uploading…',
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textTertiary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
