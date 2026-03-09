import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'gradient_button.dart';

class ImagePickerCard extends StatelessWidget {
  final Uint8List? imageBytes;
  final VoidCallback onCameraPressed;
  final VoidCallback onGalleryPressed;
  final bool isLoading;

  const ImagePickerCard({
    super.key,
    this.imageBytes,
    required this.onCameraPressed,
    required this.onGalleryPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE0F7FA),
            Color(0xFFE8F5FF),
            Color(0xFFF0F4FF),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4ECDC4).withOpacity(0.08),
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
              child: imageBytes != null
                  ? Image.memory(
                      imageBytes!,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: Colors.white,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.blue[50],
                            ),
                            child: Icon(
                              Icons.image_search,
                              size: 48,
                              color: Colors.blue[300],
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No image selected',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Select a photo to analyze',
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GradientButton(
                  onPressed: onCameraPressed,
                  label: 'Camera',
                  icon: Icons.photo_camera,
                  gradientColors: [Colors.blue[400]!, Colors.blue[600]!],
                  disabled: isLoading,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GradientButton(
                  onPressed: onGalleryPressed,
                  label: 'Gallery',
                  icon: Icons.photo_library,
                  gradientColors: [Colors.teal[400]!, Colors.teal[600]!],
                  disabled: isLoading,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
