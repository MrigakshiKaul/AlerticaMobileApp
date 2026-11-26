import 'dart:io';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_storage/firebase_storage.dart';

class AudioRecorder {
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  final FlutterSoundPlayer _player = FlutterSoundPlayer();
  String _recordingPath = '';
  bool _playerInitialized = false;
  bool _isPlaying = false;

  bool get isPlaying => _isPlaying;
  String get currentRecordingPath => _recordingPath;

  Future<void> initialize() async {
    await _initRecorder();
    await _initPlayer();
  }

  Future<void> _initRecorder() async {
    await _recorder.openRecorder();
  }

  Future<void> _initPlayer() async {
    await _player.openPlayer();
    _playerInitialized = true;
  }

  Future<List<String>> loadSavedRecordings() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('saved_recordings') ?? [];
  }

  Future<void> _saveRecordingPath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedPaths = prefs.getStringList('saved_recordings') ?? [];
    savedPaths.add(path);
    await prefs.setStringList('saved_recordings', savedPaths);
  }

  Future<bool> startRecording() async {
    try {
      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      Directory appDocDir = await getApplicationDocumentsDirectory();
      _recordingPath = '${appDocDir.path}/emergency_audio_$timestamp.aac';

      await _recorder.startRecorder(
        toFile: _recordingPath,
        codec: Codec.aacADTS,
      );

      return true;
    } catch (e) {
      print('Error starting recording: $e');
      return false;
    }
  }

  Future<void> stopRecording() async {
    try {
      await _recorder.stopRecorder();
      await _saveRecordingPath(_recordingPath);

      // Upload to Firebase Storage
      await _uploadToFirebase(_recordingPath);
    } catch (e) {
      print('Error stopping recording: $e');
    }
  }

  Future<void> _uploadToFirebase(String filePath) async {
  File file = File(filePath);
  if (!file.existsSync()) {
    print('File does not exist: $filePath');
    return;
  }

  try {
    String fileName = filePath.split('/').last;
    Reference storageRef = FirebaseStorage.instance.ref('recordings/$fileName');
    
    final uploadTask = await storageRef.putFile(file);
    final downloadUrl = await uploadTask.ref.getDownloadURL();
    
    print('✅ File uploaded successfully: $fileName');
    print('📥 Download URL: $downloadUrl');
  } catch (e) {
    print('❌ Error uploading to Firebase: $e');
  }
}


  Future<void> playRecording() async {
    if (_playerInitialized && File(_recordingPath).existsSync()) {
      try {
        await _player.startPlayer(
          fromURI: _recordingPath,
          codec: Codec.aacADTS,
          whenFinished: () {
            _isPlaying = false;
          },
        );
        _isPlaying = true;
      } catch (e) {
        print('Error playing recording: $e');
      }
    } else {
      print('Player not initialized or file does not exist');
    }
  }

  Future<void> stopPlayback() async {
    if (_player.isPlaying) {
      try {
        await _player.stopPlayer();
        _isPlaying = false;
      } catch (e) {
        print('Error stopping playback: $e');
      }
    }
  }

  Future<void> playSpecificRecording(String path) async {
    if (_playerInitialized && File(path).existsSync()) {
      try {
        await _player.startPlayer(
          fromURI: path,
          codec: Codec.aacADTS,
          whenFinished: () {
            _isPlaying = false;
          },
        );
        _isPlaying = true;
        _recordingPath = path;
      } catch (e) {
        print('Error playing recording: $e');
      }
    }
  }

  Future<bool> deleteRecording(String path) async {
    try {
      File file = File(path);
      if (await file.exists()) {
        await file.delete();
      }

      final prefs = await SharedPreferences.getInstance();
      List<String> savedPaths = prefs.getStringList('saved_recordings') ?? [];
      savedPaths.remove(path);
      await prefs.setStringList('saved_recordings', savedPaths);

      return true;
    } catch (e) {
      print('Error deleting recording: $e');
      return false;
    }
  }

  void dispose() {
    stopPlayback();
    _recorder.closeRecorder();
    _player.closePlayer();
  }
}
