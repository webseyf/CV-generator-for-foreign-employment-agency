import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

class ImageCropDialog extends StatefulWidget {
  final String imagePath;
  final double aspectRatio; // width / height
  final String title;

  const ImageCropDialog({
    super.key,
    required this.imagePath,
    required this.aspectRatio,
    required this.title,
  });

  @override
  State<ImageCropDialog> createState() => _ImageCropDialogState();
}

class _ImageCropDialogState extends State<ImageCropDialog> {
  double _cropScale = 0.8; // 0.1 to 1.0 of the smallest image dimension
  double _centerX = 0.5; // 0.0 to 1.0
  double _centerY = 0.5; // 0.0 to 1.0

  img.Image? _decodedImage;
  int _imgWidth = 0;
  int _imgHeight = 0;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    try {
      final bytes = await File(widget.imagePath).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded != null) {
        setState(() {
          _decodedImage = decoded;
          _imgWidth = decoded.width;
          _imgHeight = decoded.height;
        });
      }
    } catch (e) {
      // Handle read errors
    }
  }

  Future<void> _performCrop() async {
    if (_decodedImage == null) return;
    setState(() => _isProcessing = true);

    try {
      // Calculate crop dimensions in pixels
      final double smallestDim = (_imgWidth < _imgHeight ? _imgWidth : _imgHeight).toDouble();
      
      // Determine base width & height of crop rectangle based on aspect ratio
      double cropW, cropH;
      if (widget.aspectRatio >= 1.0) {
        cropW = smallestDim * _cropScale;
        cropH = cropW / widget.aspectRatio;
      } else {
        cropH = smallestDim * _cropScale;
        cropW = cropH * widget.aspectRatio;
      }

      // Constrain crop width/height to image bounds
      if (cropW > _imgWidth) {
        cropW = _imgWidth.toDouble();
        cropH = cropW / widget.aspectRatio;
      }
      if (cropH > _imgHeight) {
        cropH = _imgHeight.toDouble();
        cropW = cropH * widget.aspectRatio;
      }

      // Calculate anchor X & Y based on centers and crop box size
      final double xAnchor = (_centerX * _imgWidth) - (cropW / 2);
      final double yAnchor = (_centerY * _imgHeight) - (cropH / 2);

      // Clamp coordinates to image boundaries
      final int finalX = xAnchor.clamp(0.0, (_imgWidth - cropW).toDouble()).round();
      final int finalY = yAnchor.clamp(0.0, (_imgHeight - cropH).toDouble()).round();
      final int finalW = cropW.round();
      final int finalH = cropH.round();

      // Crop using pure Dart image package
      final cropped = img.copyCrop(
        _decodedImage!,
        x: finalX,
        y: finalY,
        width: finalW,
        height: finalH,
      );

      // Resize to final responsive resolution
      final int targetWidth = widget.aspectRatio > 1.0 ? 800 : 600;
      final int targetHeight = (targetWidth / widget.aspectRatio).round();
      final resized = img.copyResize(cropped, width: targetWidth, height: targetHeight);

      // Save to temp file
      final tempDir = await getTemporaryDirectory();
      final tempPath = p.join(tempDir.path, 'cropped_${const Uuid().v4()}.jpg');
      await File(tempPath).writeAsBytes(img.encodeJpg(resized, quality: 90));

      if (mounted) {
        Navigator.of(context).pop(tempPath);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error cropping image: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold)),
      content: _decodedImage == null
          ? const SizedBox(
              width: 300,
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            )
          : SizedBox(
              width: 550,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Image viewport with crop overlay box
                  Container(
                    height: 300,
                    width: 500,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        // Image fit inside box
                        Center(
                          child: Image.file(
                            File(widget.imagePath),
                            fit: BoxFit.contain,
                          ),
                        ),
                        
                        // Real-time Crop bounding box indicator
                        Positioned.fill(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              // We will draw a simple overlay representing the cropped box
                              return CustomPaint(
                                painter: CropOverlayPainter(
                                  aspectRatio: widget.aspectRatio,
                                  scale: _cropScale,
                                  centerX: _centerX,
                                  centerY: _centerY,
                                ),
                              );
                            },
                          ),
                        ),
                        if (_isProcessing)
                          Container(
                            color: Colors.black54,
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Sliders
                  _buildSlider(
                    label: 'Size / Zoom',
                    value: _cropScale,
                    min: 0.2,
                    max: 1.0,
                    onChanged: (v) => setState(() => _cropScale = v),
                  ),
                  _buildSlider(
                    label: 'Position X',
                    value: _centerX,
                    min: 0.1,
                    max: 0.9,
                    onChanged: (v) => setState(() => _centerX = v),
                  ),
                  _buildSlider(
                    label: 'Position Y',
                    value: _centerY,
                    min: 0.1,
                    max: 0.9,
                    onChanged: (v) => setState(() => _centerY = v),
                  ),
                ],
              ),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _decodedImage == null || _isProcessing ? null : _performCrop,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Apply Crop'),
        ),
      ],
    );
  }

  Widget _buildSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class CropOverlayPainter extends CustomPainter {
  final double aspectRatio;
  final double scale;
  final double centerX;
  final double centerY;

  CropOverlayPainter({
    required this.aspectRatio,
    required this.scale,
    required this.centerX,
    required this.centerY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black45
      ..style = PaintingStyle.fill;

    // Determine the viewport boundaries mapping the crop rectangle
    final double smallestDim = size.width < size.height ? size.width : size.height;
    
    double cropW, cropH;
    if (aspectRatio >= 1.0) {
      cropW = smallestDim * scale;
      cropH = cropW / aspectRatio;
    } else {
      cropH = smallestDim * scale;
      cropW = cropH * aspectRatio;
    }

    final double rectX = (centerX * size.width) - (cropW / 2);
    final double rectY = (centerY * size.height) - (cropH / 2);
    
    final cropRect = Rect.fromLTWH(
      rectX.clamp(0.0, size.width - cropW),
      rectY.clamp(0.0, size.height - cropH),
      cropW,
      cropH,
    );

    // Draw opaque masks around the selection crop rect
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, cropRect.top), paint); // Top mask
    canvas.drawRect(Rect.fromLTWH(0, cropRect.bottom, size.width, size.height - cropRect.bottom), paint); // Bottom mask
    canvas.drawRect(Rect.fromLTWH(0, cropRect.top, cropRect.left, cropRect.height), paint); // Left mask
    canvas.drawRect(Rect.fromLTWH(cropRect.right, cropRect.top, size.width - cropRect.right, cropRect.height), paint); // Right mask

    // Draw selection border line
    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawRect(cropRect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CropOverlayPainter oldDelegate) {
    return oldDelegate.aspectRatio != aspectRatio ||
        oldDelegate.scale != scale ||
        oldDelegate.centerX != centerX ||
        oldDelegate.centerY != centerY;
  }
}
