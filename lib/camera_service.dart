import 'dart:io';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';

class CameraService {
  CameraController? _controller;

  Future<void> init() async {
    final cameras = await availableCameras();
    if (cameras.isNotEmpty) {
      _controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
      );
      await _controller!.initialize();
    }
  }

  Future<String?> captureImage() async {
    if (_controller == null || !_controller!.value.isInitialized) return null;

    final directory = await getApplicationDocumentsDirectory();
    final path = '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _controller!.takePicture().then((XFile file) {
      return file.saveTo(path);
    });
    return path;
  }

  void dispose() {
    _controller?.dispose();
  }
}
