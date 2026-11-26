import 'package:flutter/material.dart';
import 'login_page.dart';
import 'settings_page.dart';
import 'emergency_contacts_page.dart';
import 'community_section.dart'; // Imported CommunitySection widget
import 'safety_stats.dart'; // Updated to use SafetyDashboard
import 'news_section.dart'; // Import NewsSection widget
import 'activity_page.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:my_app/sos/emergency_capture_page.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late GoogleMapController _mapController;
  double _zoomLevel = 14.0;

  // Voice detection variables
  late stt.SpeechToText _speech;
  bool _isListening = false;
  final List<String> buzzWords = ["help", "stop", "emergency", "police"];
  // Update with your backend endpoint URL
  final String serverUrl =
      "https://us-central1-alertica-main.cloudfunctions.net/api/trigger";

  Timer? _restartTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _requestCameraPermission();
    _initializeVoiceDetection(); // Start voice detection as soon as the app starts
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      // Permission granted, nothing special needed.
    } else if (status.isDenied) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Camera permission is required to use this feature."),
          ),
        );
      }
    } else if (status.isPermanentlyDenied) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              "Camera permission is permanently denied. Please enable it in settings.",
            ),
            action: SnackBarAction(
              label: "Settings",
              onPressed: () {
                openAppSettings();
              },
            ),
          ),
        );
      }
    }
  }

  /// Initialize and start voice detection with continuous listening.
  Future<void> _initializeVoiceDetection() async {
    _speech = stt.SpeechToText();
    final micStatus = await Permission.microphone.request();
    if (micStatus.isGranted) {
      bool available = await _speech.initialize(
        onStatus: (status) {
          print("Speech status: $status");
          // If listening stops unexpectedly, restart it.
          if ((status == "done" || status == "notListening") && _isListening) {
            print("Restarting listening from onStatus callback...");
            _restartListening();
          }
        },
        onError: (errorNotification) {
          print("Speech error: $errorNotification");
          // For permanent errors (like error_no_match), reinitialize and restart listening.
          if (_isListening &&
              errorNotification.toString().contains("permanent")) {
            print("Permanent error encountered. Reinitializing...");
            Future.delayed(const Duration(seconds: 1), () async {
              bool available = await _speech.initialize(
                onStatus: (status) {
                  print("Speech status (reinit): $status");
                  if ((status == "done" || status == "notListening") &&
                      _isListening) {
                    _restartListening();
                  }
                },
                onError: (error) {
                  print("Speech error (reinit): $error");
                },
              );
              if (available) {
                _startListening();
              } else {
                print("Speech recognition unavailable after reinitialization.");
              }
            });
          } else if (_isListening) {
            _restartListening();
          }
        },
      );
      if (available) {
        print("Speech recognition initialized.");
        _startListening();
      } else {
        print("Speech recognition unavailable.");
      }
    } else {
      print("Microphone permission not granted.");
    }
  }

  void _startListening() {
    setState(() {
      _isListening = true;
    });
    _speech.listen(
      onResult: (result) {
        String transcription = result.recognizedWords;
        print("Transcription: $transcription");
        // Check for emergency buzz words
        for (final word in buzzWords) {
          if (transcription.toLowerCase().contains(word)) {
            _notifyServer(transcription);
            break; // Trigger only once per detection cycle
          }
        }
      },
      listenMode: stt.ListenMode.dictation,
      partialResults: true,
      // You can adjust these durations as needed.
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 5),
    );
  }

  void _restartListening() {
    _restartTimer?.cancel();
    _restartTimer = Timer(const Duration(seconds: 1), () {
      if (_isListening) {
        print("Restarting listening now...");
        _speech.stop();
        _startListening();
      }
    });
  }

  /// Notify the server when an emergency buzz word is detected.
  Future<void> _notifyServer(String text) async {
    print("Notifying server with transcription: $text");
    try {
      final response = await http.post(
        Uri.parse(serverUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"transcription": text}),
      );
      if (response.statusCode == 200) {
        print("Server notified successfully.");
      } else {
        print("Error notifying server: ${response.statusCode}");
      }
    } catch (e) {
      print("Exception while notifying server: $e");
    }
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
      appBar: AppBar(
        title: const Text("Alertica"),
        actions: [
          IconButton(
            icon: const Icon(Icons.sos, color: Colors.red),
            onPressed: () async {
              // Optional: subtle indicator that emergency was triggered
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Emergency sent"),
                  duration: Duration(seconds: 1),
                ),
              );

              final result = await EmergencyService().captureEmergencyImages(
                context,
              );
              debugPrint("Emergency capture result: $result");
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.chat), text: "SOCIAL"),
            Tab(icon: Icon(Icons.bar_chart), text: "STATS"),
            Tab(icon: Icon(Icons.folder), text: "ACTIVITY"),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: TabBarView(
          controller: _tabController,
          children: [buildSocialTab(), buildStatsTab(), buildActivityTab()],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const EmergencyContactsPage(),
            ),
          );
        },
        icon: const Icon(Icons.contacts),
        label: const Text("Emergency Contacts"),
      ),
    );
  }

  Widget buildSocialTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const CommunitySection(),
          const SizedBox(height: 10),
          const NewsSection(), // Updated to use NewsSection widget
        ],
      ),
    );
  }

  Widget buildStatsTab() {
    return const SafetyDashboard();
  }

  Widget buildActivityTab() {
    // Directly return the MapPage widget here
    return const ActivityPage(); // Displaying the Map Page directly
  }
}
