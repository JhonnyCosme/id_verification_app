import 'package:edge_detection/edge_detection.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:camera/camera.dart';

class DocumentDetectorService {
  bool isProcessing = false;
  CameraController? cameraController;

  Future<void> initialize() async {
    // Inicializar la cámara
    final cameras = await availableCameras();
    if (cameras.isEmpty) throw Exception('No cameras available');

    cameraController = CameraController(cameras[0], ResolutionPreset.high);
    await cameraController?.initialize();
  }

  Future<String?> detectAndCropDocument(String imagePath) async {
    try {
      // Usar Edge Detection para detectar los bordes
      bool? hasDocument = await EdgeDetection.detectEdge(imagePath);
      if (hasDocument != true) return null;

      // Recortar la imagen usando ImageCropper
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: imagePath,
        aspectRatio: const CropAspectRatio(
            ratioX: 1.586, ratioY: 1), // Ratio ID estándar
        compressQuality: 100,
        uiSettings: [
          AndroidUiSettings(
              toolbarTitle: 'Ajustar documento',
              toolbarColor: const Color(0xFF2196F3),
              toolbarWidgetColor: Colors.white,
              initAspectRatio: CropAspectRatioPreset.ratio3x2,
              lockAspectRatio: true),
          IOSUiSettings(
            title: 'Ajustar documento',
            aspectRatioLockEnabled: true,
            aspectRatioPickerButtonHidden: true,
          )
        ],
      );

      if (croppedFile == null) return null;

      return croppedFile.path;
    } catch (e) {
      debugPrint('Error en detección de documento: $e');
      return null;
    }
  }

  /// Captura una imagen con la cámara y ejecuta la detección/recorte.
  /// Devuelve la ruta del archivo recortado o null si no se detectó documento.
  Future<String?> captureAndDetect() async {
    if (cameraController == null || !cameraController!.value.isInitialized) {
      return null;
    }
    try {
      isProcessing = true;
      final XFile file = await cameraController!.takePicture();
      final cropped = await detectAndCropDocument(file.path);
      return cropped;
    } catch (e) {
      debugPrint('Error capturando y detectando: $e');
      return null;
    } finally {
      isProcessing = false;
    }
  }

  void dispose() {
    cameraController?.dispose();
  }
}
