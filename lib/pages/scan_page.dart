import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../services/api_service.dart';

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 50),
              const Text(
                'ACNE+',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 118, 210, 253),
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 50),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _pickImage,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: preview,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 50),
                child: Divider(
                  color: Colors.grey[300],
                  thickness: 1,
                ),
              ),
              const SizedBox(height: 28),
              if (_isLoading) const CircularProgressIndicator(),
              const SizedBox(height: 16),
              (_imageFile == null && _imageBytes == null)
                  ? const Text(
                      'Please attach photo for analyzation.',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    )
                  : Column(
                      children: [
                        const Text(
                          'Acne Care Example:',
                          style: TextStyle(
                            color: Colors.lightBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '• Wash your face gently\n'
                          '• Apply acne medication\n'
                          '• Avoid touching your face\n'
                          '• Eat a healthy diet',
                          style: TextStyle(color: Colors.grey, fontSize: 15),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}