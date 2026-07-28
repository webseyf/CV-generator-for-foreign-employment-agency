import 'dart:io';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

class CvPngGenerator {
  static Future<List<String>> generatePngs(Uint8List pdfBytes, String outputDir) async {
    final List<String> savedPaths = [];
    int pageIndex = 1;

    final dir = Directory(outputDir);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    await for (final page in Printing.raster(pdfBytes, dpi: 300)) {
      final pngBytes = await page.toPng();
      final fileName = pageIndex == 1 ? 'CV.png' : 'CV_Passport.png';
      final filePath = '${dir.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(pngBytes);
      savedPaths.add(filePath);
      pageIndex++;
    }

    return savedPaths;
  }
}
