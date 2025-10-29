import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class FaceVerificationScreen extends StatefulWidget {
  final String documentPhotoPath;

  const FaceVerificationScreen({
    super.key,
    required this.documentPhotoPath,
  });

  @override
  State<FaceVerificationScreen> createState() => _FaceVerificationScreenState();
}

class _FaceVerificationScreenState extends State<FaceVerificationScreen> {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  // Removed unused field _isProcessing
  bool _isLivenessDetected = false;
  bool _isFaceMatched = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final front = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _controller = CameraController(
      front,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
        _startLivenessDetection();
      }
    } catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  void _startLivenessDetection() {
    // TODO: Implement real liveness detection
    // For demo purposes, we'll simulate the process
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isLivenessDetected = true;
        });
        _startFaceMatching();
      }
    });
  }

  // Removed unused field _capturedImagePath

  Future<void> _startFaceMatching() async {
    if (!mounted) return;

    try {
      // Capturar la imagen actual
      final image = await _controller?.takePicture();

      if (image != null && mounted) {
        // TODO: Implement real face matching using image.path
        // For demo purposes, we'll simulate the process
        await Future.delayed(const Duration(seconds: 2));

        if (mounted) {
          setState(() {
            _isFaceMatched = true;
          });
        }
      }
    } catch (e) {
      debugPrint('Error capturando imagen: $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0F1E),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF3B82F6),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Expanded(
                    child: Text(
                      'Verificación Facial',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Camera preview and document photo comparison
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Live camera
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            'Captura en vivo',
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: const Color(0xFF334155),
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: CameraPreview(_controller!),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Document photo
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            'Foto del documento',
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: const Color(0xFF334155),
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Image.file(
                                  File(widget.documentPhotoPath),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Status indicators
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildVerificationStep(
                    'Detección de vida',
                    _isLivenessDetected,
                    'Verificando que sea una persona real...',
                    'Verificación completada',
                  ),
                  const SizedBox(height: 8),
                  _buildVerificationStep(
                    'Comparación facial',
                    _isFaceMatched,
                    'Comparando con la foto del documento...',
                    'Las fotos coinciden',
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLivenessDetected && _isFaceMatched
                          ? () => Navigator.pop(context, true)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Continuar'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationStep(
    String title,
    bool isCompleted,
    String processingText,
    String completedText,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isCompleted
                  ? Colors.green.withAlpha(51)
                  : const Color(0xFF334155),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(Icons.check, color: Colors.green, size: 20)
                  : const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF3B82F6),
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isCompleted ? completedText : processingText,
                  style: TextStyle(
                    color: isCompleted
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF60A5FA),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
