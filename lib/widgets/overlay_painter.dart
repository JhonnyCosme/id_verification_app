import 'dart:convert';
import 'package:flutter/material.dart';

class OverlayPainter extends CustomPainter {
  final String visualJson;
  final Map<String, double>? faceBbox;
  final bool showFaceOnly;

  OverlayPainter(
      {required this.visualJson, this.faceBbox, this.showFaceOnly = false});

  @override
  void paint(Canvas canvas, Size size) {
    final blockPaint = Paint()
      ..color = const Color.fromRGBO(59, 130, 246, 0.25)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = const Color(0xFF3B82F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final facePaint = Paint()
      ..color = const Color.fromRGBO(76, 175, 80, 0.25)
      ..style = PaintingStyle.fill;

    final faceBorder = Paint()
      ..color = const Color(0xFF4CAF50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    try {
      final list = jsonDecode(visualJson) as List<dynamic>;
      if (!showFaceOnly) {
        for (final item in list) {
          final bbox = item['boundingBox'];
          if (bbox == null) continue;
          final left = (bbox['left'] as num).toDouble() * size.width;
          final top = (bbox['top'] as num).toDouble() * size.height;
          final w = (bbox['width'] as num).toDouble() * size.width;
          final h = (bbox['height'] as num).toDouble() * size.height;
          final r = Rect.fromLTWH(left, top, w, h);
          canvas.drawRect(r, blockPaint);
          canvas.drawRect(r, borderPaint);
        }
      }

      if (faceBbox != null) {
        final fb = faceBbox!;
        final left = (fb['left'] ?? 0.0) * size.width;
        final top = (fb['top'] ?? 0.0) * size.height;
        final w = (fb['width'] ?? 0.0) * size.width;
        final h = (fb['height'] ?? 0.0) * size.height;
        final r = Rect.fromLTWH(left, top, w, h);
        canvas.drawRect(r, facePaint);
        canvas.drawRect(r, faceBorder);
      }
    } catch (_) {
      // ignore parse errors
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
