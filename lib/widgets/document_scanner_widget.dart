import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../services/document_detector_service.dart';

class DocumentScannerWidget extends StatefulWidget {
  final Function(String) onDocumentScanned;
  final Function(String)? onError;

  const DocumentScannerWidget({
    super.key,
    required this.onDocumentScanned,
    this.onError,
  });

  @override
  State<DocumentScannerWidget> createState() => _DocumentScannerWidgetState();
}

class _DocumentScannerWidgetState extends State<DocumentScannerWidget> {
  final _documentDetector = DocumentDetectorService();
  bool _isInitialized = false;
  String? _lastError;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      await _documentDetector.initialize();
      // Auto-capture and sound features removed — manual/explicit capture only.
      setState(() => _isInitialized = true);
    } catch (e) {
      setState(() {
        _lastError = e.toString();
        _isInitialized = false;
      });
      widget.onError?.call(e.toString());
    }
  }

  @override
  void dispose() {
    _documentDetector.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_lastError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              'Error: $_lastError',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _initializeCamera,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (!_isInitialized || _documentDetector.cameraController == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Stack(
      children: [
        Positioned.fill(
          child: CameraPreview(_documentDetector.cameraController!),
        ),
        // Guías de alineación
        CustomPaint(
          size: Size.infinite,
          painter: DocumentGuidesPainter(),
        ),
        // Indicador de procesamiento
        if (_documentDetector.isProcessing)
          const Positioned(
            top: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Card(
                color: Colors.black87,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'Procesando documento...',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        // Botón de captura manual
        Positioned(
          bottom: 24,
          left: 0,
          right: 0,
          child: Center(
            child: FloatingActionButton(
              onPressed: _onCapturePressed,
              backgroundColor: const Color(0xFF3B82F6),
              child: const Icon(Icons.camera_alt),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _onCapturePressed() async {
    if (_documentDetector.isProcessing) return;
    setState(() {}); // refresh to show processing state
    final result = await _documentDetector.captureAndDetect();
    if (result != null) {
      widget.onDocumentScanned(result);
    } else {
      setState(() {});
      widget.onError?.call('No se detectó documento. Intente nuevamente.');
    }
  }
}

class DocumentGuidesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withAlpha(128)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Dibujar rectángulo guía para ID (ratio ~1.586:1)
    final width = size.width * 0.8;
    final height = width / 1.586;
    final left = (size.width - width) / 2;
    final top = (size.height - height) / 2;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, width, height),
      const Radius.circular(8),
    );

    canvas.drawRRect(rect, paint);

    // Dibujar esquinas
    final cornerSize = width * 0.1;
    final cornerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    // Esquina superior izquierda
    canvas.drawPath(
      Path()
        ..moveTo(left, top + cornerSize)
        ..lineTo(left, top)
        ..lineTo(left + cornerSize, top),
      cornerPaint,
    );

    // Esquina superior derecha
    canvas.drawPath(
      Path()
        ..moveTo(left + width - cornerSize, top)
        ..lineTo(left + width, top)
        ..lineTo(left + width, top + cornerSize),
      cornerPaint,
    );

    // Esquina inferior izquierda
    canvas.drawPath(
      Path()
        ..moveTo(left, top + height - cornerSize)
        ..lineTo(left, top + height)
        ..lineTo(left + cornerSize, top + height),
      cornerPaint,
    );

    // Esquina inferior derecha
    canvas.drawPath(
      Path()
        ..moveTo(left + width - cornerSize, top + height)
        ..lineTo(left + width, top + height)
        ..lineTo(left + width, top + height - cornerSize),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
