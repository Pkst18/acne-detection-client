import 'package:flutter/material.dart';

class Detection {
  final String type;
  final Rect bbox;
  final double confidence;
  Detection({required this.type, required this.bbox, required this.confidence});
}

class DetectionOverlay extends StatelessWidget {
  final List<Detection> detections;
  final Size imageSize; // intrinsic size for overlay scaling
  DetectionOverlay({
    super.key,
    required this.detections,
    required this.imageSize,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaleX = constraints.maxWidth / imageSize.width;
        final scaleY = constraints.maxHeight / imageSize.height;
        return Stack(
          children: detections.map((d) {
            final rect = Rect.fromLTWH(
              d.bbox.left * scaleX,
              d.bbox.top * scaleY,
              d.bbox.width * scaleX,
              d.bbox.height * scaleY,
            );
            return Positioned(
              left: rect.left,
              top: rect.top,
              width: rect.width,
              height: rect.height,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(width: 2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    margin: const EdgeInsets.all(2),
                    child: Text(
                      '${d.type} ${(d.confidence * 100).toStringAsFixed(0)}%',
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
