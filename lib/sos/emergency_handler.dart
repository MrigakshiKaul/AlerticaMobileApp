import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:my_app/sos/audio_recorder.dart';
import 'package:my_app/sos/sms_service.dart';
import 'package:my_app/sos/emergency_capture_page.dart';

/// A simplified emergency handler that maintains the original SOS page flow
/// while extracting core emergency functionality.
class EmergencyHandler {
  // Callback function for UI updates
  final Function(BuildContext) showEmergencyDialog;
  final Function(BuildContext, String) showPermissionDeniedDialog;

  // Audio recorder reference
  final AudioRecorder audioRecorder;

  // Constructor
  EmergencyHandler({
    required this.showEmergencyDialog,
    required this.showPermissionDeniedDialog,
    required this.audioRecorder,
  });

  /// Check location permissions
  Future<bool> checkLocationPermissions() async {
    return await SMSService.requestPermissions();
  }

  /// Send emergency alert - includes SMS, starts recording, and captures images
  Future<bool> sendEmergency(
    BuildContext context,
    bool locationPermissionGranted,
  ) async {
    bool smsSent = false;

    if (locationPermissionGranted) {
      smsSent = await SMSService.sendSOSMessage();
    }

    // Request microphone permission before recording
    var micStatus = await Permission.microphone.request();
    if (micStatus.isGranted) {
      // Capture emergency images automatically
      _captureEmergencyImages(context);

      // Show the emergency dialog
      showEmergencyDialog(context);
      return true;
    } else {
      showPermissionDeniedDialog(context, 'Microphone');
      return false;
    }
  }

  /// Automatically capture and upload emergency images
  Future<void> _captureEmergencyImages(BuildContext context) async {
    final result = await EmergencyService().captureEmergencyImages(context);
    debugPrint("Emergency capture result: $result");
  }

  /// Start recording audio
  Future<bool> startRecording() async {
    return await audioRecorder.startRecording();
  }

  /// Stop recording audio
  Future<void> stopRecording(BuildContext context) async {
    await audioRecorder.stopRecording();

    // Close the previous dialog and show completion dialog
    Navigator.pop(context);

    showEmergencyDialog(context);
  }
}
