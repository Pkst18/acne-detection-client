import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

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
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color.fromARGB(255, 115, 187, 228),
        fontFamily: 'Roboto',
      ),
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
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 24),

              // Title
              Text(
                'ACNE+',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                  foreground: Paint()
                    ..shader = const LinearGradient(
                      colors: [
                        Color.fromARGB(255, 118, 184, 223),
                        Color.fromARGB(255, 94, 190, 243),
                      ],
                    ).createShader(const Rect.fromLTWH(0, 0, 200, 70)),
                ),
              ),
              const SizedBox(height: 16),

              // Card รูป + ปุ่มเลือก
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFE3F4FF),
                            Color(0xFFF4F8FF),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: _imageBytes != null
                                  ? Image.memory(
                                      _imageBytes!,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      color: Colors.white,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: const [
                                          Icon(
                                            Icons.image_outlined,
                                            size: 48,
                                            color: Colors.grey,
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            'No image selected',
                                            style:
                                                TextStyle(color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Please attach photo for analyzation.',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _pickImage(ImageSource.camera),
                                  icon:
                                      const Icon(Icons.photo_camera_outlined),
                                  label: const Text('Camera'),
                                  style: OutlinedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _pickImage(ImageSource.gallery),
                                  icon: const Icon(
                                      Icons.photo_library_outlined),
                                  label: const Text('Gallery'),
                                  style: OutlinedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Loading indicator แทนปุ่ม Analyze
                    if (_isLoading)
                      Column(
                        children: [
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Analyzing image...',
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),

              // Error message
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: colorScheme.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            color: colorScheme.error,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 12),

              // Results (เลื่อนทั้งหน้าได้ ไม่ใช้ Expanded)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: !_hasAnalyzed
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          'Please select an image to see results.',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                      )
                    : Container(
                        key: const ValueKey('resultCard'),
                        width: double.infinity,
                        margin: const EdgeInsets.only(
                            left: 24, right: 24, bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Detected Acne Types',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // ถ้าไม่เจอสิวเลย
                            if (_detectedTypes.isEmpty)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Chip(
                                    label: Text(
                                      'No acne detected',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    backgroundColor: Colors.grey.shade100,
                                  ),
                                ],
                              )
                            else
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _detectedTypes.map((type) {
                                  return Chip(
                                    label: Text(type),
                                    backgroundColor:
                                        colorScheme.primaryContainer,
                                    labelStyle: TextStyle(
                                      color:
                                          colorScheme.onPrimaryContainer,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  );
                                }).toList(),
                              ),

                            const SizedBox(height: 20),
                            const Divider(),
                            const SizedBox(height: 20),
                            const Text(
                              'Advice',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (_adviceMap.isEmpty)
                              Text(
                                _detectedTypes.isEmpty
                                    ? 'No acne detected, no advice needed.'
                                    : 'ยังไม่มีคำแนะนำจากระบบ',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              )
                            else
                              Column(
                                children: _adviceMap.entries.map((entry) {
                                  return Container(
                                    width: double.infinity,
                                    margin:
                                        const EdgeInsets.only(bottom: 16),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          entry.key,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          entry.value.toString(),
                                          style: const TextStyle(
                                            fontSize: 14,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                          ],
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
