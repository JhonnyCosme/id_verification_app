import 'dart:io';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class CameraService {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  CameraController? get controller => _controller;

  Future<void> initialize() async {
    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        throw Exception('No se encontraron cámaras disponibles');
      }

      _controller = CameraController(
        _cameras![0],
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();
      _isInitialized = true;
    } catch (e) {
      throw Exception('Error inicializando cámara: $e');
    }
  }

  Future<String> takePicture() async {
    if (!_isInitialized || _controller == null) {
      throw Exception('La cámara no está inicializada');
    }

    try {
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = path.join(directory.path, 'id_doc_$timestamp.jpg');

      final XFile picture = await _controller!.takePicture();
      await File(picture.path).copy(filePath);

      return filePath;
    } catch (e) {
      throw Exception('Error capturando foto: $e');
    }
  }

  void dispose() {
    _controller?.dispose();
    _isInitialized = false;
  }
}
