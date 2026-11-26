import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:http/http.dart' as http;

class VoiceDetectionPage extends StatefulWidget {
  const VoiceDetectionPage({super.key});

  @override
  State<VoiceDetectionPage> createState() => _VoiceDetectionPageState();
}

class _VoiceDetectionPageState extends State<VoiceDetectionPage> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _transcription = "";
  final List<String> buzzWords = ["help", "stop", "emergency", "police"];
  final String serverUrl =
      "https://us-central1-alertica-2.cloudfunctions.net/api/trigger";

  final List<String> _debugLogs = [];
  Timer? _restartTimer;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _requestMicPermission();
  }

  Future<void> _requestMicPermission() async {
    final status = await Permission.microphone.request();
    if (status.isGranted) {
      _logDebug("Microphone permission granted.");
      _initializeSpeech();
    } else {
      _logDebug("Microphone permission not granted.");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Microphone permission is required.")),
      );
    }
  }

  Future<void> _initializeSpeech() async {
    bool available = await _speech.initialize(
      onStatus: (status) {
        _logDebug("Speech status: $status");
        // If the recognizer stops unexpectedly, restart listening.
        if ((status == "done" || status == "notListening") && _isListening) {
          _logDebug("Restarting listening from status callback...");
          _restartListening();
        }
      },
      onError: (errorNotification) async {
        _logDebug("Speech error: $errorNotification");
        // If error is permanent, reinitialize the recognizer.
        if (errorNotification.toString().contains("permanent")) {
          _logDebug("Permanent error encountered. Reinitializing...");
          await Future.delayed(const Duration(seconds: 1));
          bool available = await _speech.initialize(
            onStatus: (status) {
              _logDebug("Speech status (reinit): $status");
              if ((status == "done" || status == "notListening") &&
                  _isListening) {
                _restartListening();
              }
            },
            onError: (error) {
              _logDebug("Speech error (reinit): $error");
            },
          );
          if (available) {
            _startListening();
          } else {
            _logDebug("Speech recognition unavailable after reinitialization.");
          }
        } else if (_isListening) {
          _restartListening();
        }
      },
    );
    if (available) {
      _logDebug("Speech recognition initialized.");
      _startListening();
    } else {
      _logDebug("Speech recognition unavailable.");
    }
  }

  void _startListening() {
    setState(() {
      _isListening = true;
    });
    _speech.listen(
      onResult: (result) {
        setState(() {
          _transcription = result.recognizedWords;
        });
        _logDebug("Transcription: $_transcription");
        // Check for emergency buzz words
        for (final word in buzzWords) {
          if (_transcription.toLowerCase().contains(word)) {
            _notifyServer(_transcription);
            break; // Trigger only once per detection
          }
        }
      },
      listenMode: stt.ListenMode.dictation,
      partialResults: true,
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 5),
    );
  }

  void _restartListening() {
    _restartTimer?.cancel();
    _restartTimer = Timer(const Duration(seconds: 1), () {
      if (_isListening) {
        _logDebug("Restarting listening now...");
        _speech.stop();
        _startListening();
      }
    });
  }

  Future<void> _notifyServer(String text) async {
    _logDebug("Notifying server with transcription: $text");
    try {
      final response = await http.post(
        Uri.parse(serverUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"transcription": text}),
      );
      if (response.statusCode == 200) {
        _logDebug("Server notified successfully.");
      } else {
        _logDebug("Error notifying server: ${response.statusCode}");
      }
    } catch (e) {
      _logDebug("Exception while notifying server: $e");
    }
  }

  void _logDebug(String message) {
    print(message);
    setState(() {
      _debugLogs.add(message);
      if (_debugLogs.length > 100) _debugLogs.removeAt(0);
    });
  }

  @override
  void dispose() {
    _restartTimer?.cancel();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Voice Detection")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              _isListening ? "Listening..." : "Not Listening",
              style: const TextStyle(fontSize: 20),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Transcription: $_transcription",
              textAlign: TextAlign.center,
            ),
          ),
          const Divider(),
          const Text(
            "Debug Console:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Container(
              color: Colors.black12,
              child: ListView.builder(
                itemCount: _debugLogs.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Text(
                      _debugLogs[index],
                      style: const TextStyle(fontSize: 12),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
