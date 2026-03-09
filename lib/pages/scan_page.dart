import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../services/api_service.dart';
import '../widgets/app_header.dart';
import '../widgets/gradient_button.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  File? _imageFile;
  Uint8List? _imageBytes;
  XFile? _xfile;
  bool _isLoading = false;

  final api = ApiService(const String.fromEnvironment(
    'API_BASE',
    defaultValue: 'http://10.0.2.2:3000',
  ));

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    if (kIsWeb) {
      final b = await picked.readAsBytes();
      setState(() {
        _xfile = picked;
        _imageBytes = b;
        _imageFile = null;
      });
      _scan();
    } else {
      setState(() {
        _xfile = picked;
        _imageFile = File(picked.path);
        _imageBytes = null;
      });
      _scan();
    }
  }

  Future<void> _scan() async {
    setState(() {
      _isLoading = true;
    });
    try {
      if (kIsWeb) {
        if (_imageBytes == null || _xfile == null) return;
        await api.scanImageBytes(_imageBytes!, filename: _xfile!.name);
      } else {
        if (_imageFile == null) return;
        await api.scanImageFile(_imageFile!);
      }

      if (!mounted) return;
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget preview;
    if (kIsWeb) {
      preview = _imageBytes == null
          ? const Center(child: Text('Please attach photo'))
          : Image.memory(_imageBytes!, fit: BoxFit.cover);
    } else {
      preview = _imageFile == null
          ? const Center(child: Text('Please attach photo'))
          : Image.file(_imageFile!, fit: BoxFit.cover);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppHeader(
                    title: 'ACNE+',
                    subtitle: 'Skin Analysis Tool',
                  ),
                  const SizedBox(height: 40),
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 400),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFE0F7FA),
                          Color(0xFFF0F4FF),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF4ECDC4).withOpacity(0.08),
                          blurRadius: 30,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: preview,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _isLoading ? 'Analyzing...' : 'Select a photo to scan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 16),
                        GradientButton(
                          onPressed: _isLoading ? () {} : _pickImage,
                          label: _isLoading ? 'Analyzing...' : 'Choose Photo',
                          icon: _isLoading ? Icons.hourglass_empty : Icons.photo_library,
                          gradientColors: [
                            Colors.blue[400]!,
                            Colors.blue[600]!,
                          ],
                          disabled: _isLoading,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}