import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_storage/firebase_storage.dart';

class EmergencyService {
  static final EmergencyService _instance = EmergencyService._internal();

  factory EmergencyService() {
    return _instance;
  }

  EmergencyService._internal();
  bool _isBusy = false;

  Future<Map<String, dynamic>> captureEmergencyImages(
    BuildContext context,
  ) async {
    if (_isBusy) {
      debugPrint("Emergency capture already in progress");
      return {'success': false, 'message': 'Another capture is in progress'};
    }

    _isBusy = true;

    // Check camera permission
    final status = await Permission.camera.status;
    if (!status.isGranted) {
      final requestStatus = await Permission.camera.request();
      if (!requestStatus.isGranted) {
        _isBusy = false;
        return {'success': false, 'message': 'Camera permission denied'};
      }
    }

    String? frontUrl;
    String? backUrl;

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _isBusy = false;
        return {'success': false, 'message': 'No cameras found'};
      }

      // Select front and back cameras
      final frontCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      // Capture images sequentially
      frontUrl = await _captureAndUpload(frontCamera, 'front');
      backUrl = await _captureAndUpload(backCamera, 'back');

      _isBusy = false;
      return {'success': true, 'frontUrl': frontUrl, 'backUrl': backUrl};
    } catch (e) {
      debugPrint("Emergency capture error: $e");
      _isBusy = false;
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<String?> _captureAndUpload(
    CameraDescription camera,
    String type,
  ) async {
    CameraController controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await controller.initialize();
      debugPrint("${type.toUpperCase()} camera initialized");

      final image = await controller.takePicture();

      // Save image to local directory
      final directory = await getApplicationDocumentsDirectory();
      final path =
          '${directory.path}/${type}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await image.saveTo(path);

      debugPrint("${type.toUpperCase()} image saved: $path");

      await controller.dispose(); // Cleanup resources
      return await _uploadImageToFirebase(File(path), type);
    } catch (e) {
      debugPrint("Error capturing $type image: $e");
      await controller.dispose(); // Ensure cleanup
      return null;
    }
  }

  Future<String?> _uploadImageToFirebase(File file, String folderName) async {
    try {
      String fileName =
          '${folderName}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      debugPrint("Uploading $folderName image to Firebase: $fileName");

      Reference ref = FirebaseStorage.instance
          .ref()
          .child('CapturedImages')
          .child(fileName);

      UploadTask uploadTask = ref.putFile(file);

      TaskSnapshot snapshot = await uploadTask;

      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      debugPrint("Error uploading $folderName image: $e");
      return null;
    }
  }
}
