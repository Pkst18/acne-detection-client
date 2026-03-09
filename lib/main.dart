import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'constants/app_theme.dart';
import 'widgets/app_header.dart';
import 'widgets/image_picker_card.dart';
import 'widgets/loading_indicator.dart';
import 'widgets/error_banner.dart';
import 'widgets/detection_results.dart';

void main() {
  runApp(const AcneApp());
}

class AcneApp extends StatelessWidget {
  const AcneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ACNE+',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AcneHomePage(),
    );
  }
}

class AcneHomePage extends StatefulWidget {
  const AcneHomePage({super.key});

  @override
  State<AcneHomePage> createState() => _AcneHomePageState();
}

class _AcneHomePageState extends State<AcneHomePage> {
  /// เปลี่ยน URL ให้ตรงกับ backend ที่รันอยู่
  /// - Flutter Web / Desktop: http://localhost:8000
  /// - Android Emulator:      http://10.0.2.2:8000
  /// - มือถือจริง:           http://<ip ของเครื่องที่รัน backend>:8000
  static const String baseUrl = 'http://localhost:8000';

  final ImagePicker _picker = ImagePicker();

  Uint8List? _imageBytes;
  bool _isLoading = false;
  List<String> _detectedTypes = [];
  Map<String, dynamic> _adviceMap = {};
  String? _errorMessage;
  bool _hasAnalyzed = false; // เคยวิเคราะห์แล้วหรือยัง

  Future<void> _pickImage(ImageSource source) async {
    final XFile? picked =
        await _picker.pickImage(source: source, imageQuality: 90);

    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _imageBytes = bytes; // รูปต้นฉบับ
        _detectedTypes = [];
        _adviceMap = {};
        _errorMessage = null;
        _hasAnalyzed = false; // รีเซ็ตสถานะวิเคราะห์
      });

      // เลือกเสร็จแล้ววิเคราะห์เลย
      await _analyze();
    }
  }

  Future<void> _analyze() async {
    if (_imageBytes == null) {
      setState(() {
        _errorMessage = 'กรุณาเลือกหรือถ่ายรูปก่อนนะ';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final uri = Uri.parse('$baseUrl/upload');

      final request = http.MultipartRequest('POST', uri)
        ..files.add(
          http.MultipartFile.fromBytes(
            'file',
            _imageBytes!,
            filename: 'acne.jpg',
            contentType: MediaType('image', 'jpeg'),
          ),
        );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        if ((data['status'] ?? '') == 'ok') {
          final types = (data['detected_types'] as List?) ?? [];
          final adviceRaw = (data['advice'] as Map?) ?? {};

          // ดึง output_image (base64) จาก backend
          final String? outputImageB64 =
              data['output_image'] != null ? data['output_image'].toString() : null;

          Uint8List? processedBytes;
          if (outputImageB64 != null && outputImageB64.isNotEmpty) {
            // บางทีจะมาในรูปแบบ "data:image/jpeg;base64,xxxxx"
            final cleaned = outputImageB64.contains(',')
                ? outputImageB64.split(',').last
                : outputImageB64;

            processedBytes = base64Decode(cleaned);
          }

          setState(() {
            _hasAnalyzed = true; // วิเคราะห์เสร็จแล้ว

            // ถ้าได้รูป detect แล้ว ให้เอามาแทนรูป preview
            if (processedBytes != null) {
              _imageBytes = processedBytes;
            }

            _detectedTypes =
                types.map((e) => e.toString()).toList(growable: false);

            _adviceMap = adviceRaw.map(
              (key, value) => MapEntry(key.toString(), value),
            );
          });
        } else {
          setState(() {
            _errorMessage = data['message']?.toString() ?? 'Unknown error';
          });
        }
      } else {
        setState(() {
          _errorMessage =
              'Server error: ${response.statusCode} ${response.reasonPhrase}';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Request failed: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header
              AppHeader(
                title: 'ACNE+',
                subtitle: 'Acne Detection & Analysis',
              ),

              // Image Picker Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    ImagePickerCard(
                      imageBytes: _imageBytes,
                      onCameraPressed: () => _pickImage(ImageSource.camera),
                      onGalleryPressed: () => _pickImage(ImageSource.gallery),
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 16),
                    if (_isLoading) const LoadingIndicator(),
                    const SizedBox(height: 8),
                  ],
                ),
              ),

              // Error Message
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ErrorBanner(message: _errorMessage!),
                ),

              const SizedBox(height: 12),

              // Detection Results
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: !_hasAnalyzed
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'Select an image to scan and analyze',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )
                    : Container(
                        key: const ValueKey('resultCard'),
                        width: double.infinity,
                        margin: const EdgeInsets.only(
                            left: 20, right: 20, bottom: 16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: DetectionResults(
                          detectedTypes: _detectedTypes,
                          adviceMap: _adviceMap,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
