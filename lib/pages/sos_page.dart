import 'dart:async';
import 'package:flutter/material.dart';
import 'package:my_app/sos/audio_recorder.dart';
import 'package:my_app/sos/save_recording.dart';
import 'package:my_app/sos/emergency_handler.dart';

class SOSPage extends StatefulWidget {
  const SOSPage({super.key});

  @override
  State<SOSPage> createState() => _SOSPageState();
}

class _SOSPageState extends State<SOSPage> {
  int _countdown = 10;
  late Timer _timer;
  bool _emergencySent = false;
  bool _isRecording = false;
  bool _recordingComplete = false;
  int _recordingCountdown = 10;
  late Timer _recordingTimer;
  bool _locationPermissionGranted = false;

  // Audio handling
  late AudioRecorder _audioRecorder;
  List<String> _savedRecordings = [];

  // Emergency handler
  late EmergencyHandler _emergencyHandler;

  @override
  void initState() {
    super.initState();
    _audioRecorder = AudioRecorder();
    _audioRecorder.initialize();

    // Initialize emergency handler
    _emergencyHandler = EmergencyHandler(
      showEmergencyDialog: _showEmergencyDialog,
      showPermissionDeniedDialog: _showPermissionDeniedDialog,
      audioRecorder: _audioRecorder,
    );

    _checkPermissions();
    _startCountdown();
    _loadSavedRecordings();
  }

  Future<void> _checkPermissions() async {
    _locationPermissionGranted =
        await _emergencyHandler.checkLocationPermissions();
  }

  // Load previously saved recordings
  Future<void> _loadSavedRecordings() async {
    _savedRecordings = await _audioRecorder.loadSavedRecordings();
    setState(() {});
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_countdown > 0) {
          _countdown--;
        } else {
          _timer.cancel();
          if (!_emergencySent) {
            _sendEmergency();
            _emergencySent = true;
          }
        }
      });
    });
  }

  void _sendEmergency() async {
    // Use the emergency handler to send the emergency
    bool success = await _emergencyHandler.sendEmergency(
      context,
      _locationPermissionGranted,
    );

    if (success) {
      // Start recording
      _startRecording();
    }
  }

  void _showEmergencyDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('EMERGENCY ALERT'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Emergency signal has been sent!'),
              if (_locationPermissionGranted)
                const Text('\nSMS alert sent with your location.'),
              if (!_locationPermissionGranted)
                const Text('\nLocation permission not granted. SMS not sent.'),
              if (_isRecording) ...[
                const SizedBox(height: 10),
                const Text('Recording audio...'),
              ] else if (_recordingComplete) ...[
                const SizedBox(height: 10),
                const Text('Audio recorded successfully!'),
              ],
            ],
          ),
          backgroundColor: Colors.red.shade800,
          actions: [
            if (_recordingComplete)
              TextButton(
                child: const Text('OK', style: TextStyle(color: Colors.white)),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
          ],
        );
      },
    );
  }

  void _showPermissionDeniedDialog(
    BuildContext context,
    String permissionType,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('$permissionType Permission Required'),
            content: Text(
              'Operation cannot continue without $permissionType permission.',
            ),
            actions: [
              TextButton(
                child: const Text('OK'),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context); // Go back to main alert dialog
                  Navigator.pop(context); // Return to calculator
                },
              ),
            ],
          ),
    );
  }

  Future<void> _startRecording() async {
    bool started = await _emergencyHandler.startRecording();

    if (started) {
      setState(() {
        _isRecording = true;
        _recordingCountdown = 10;
      });

      // Start recording countdown
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          if (_recordingCountdown > 0) {
            _recordingCountdown--;
          } else {
            _stopRecording();
            _recordingTimer.cancel();
          }
        });
      });
    }
  }

  Future<void> _stopRecording() async {
    await _emergencyHandler.stopRecording(context);

    setState(() {
      _isRecording = false;
      _recordingComplete = true;
    });

    // Reload recordings list
    await _loadSavedRecordings();
  }

  // Toggle between play and pause
  Future<void> _togglePlayback() async {
    if (_audioRecorder.isPlaying) {
      await _audioRecorder.stopPlayback();
    } else {
      await _audioRecorder.playRecording();
    }
    setState(() {});
  }

  void _cancelEmergency() {
    if (!_emergencySent) {
      _timer.cancel();
      Navigator.of(context).pop();
    }
  }

  void _showSavedRecordings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SavedRecordingsPage(recordings: _savedRecordings),
      ),
    );
  }

  // Manually trigger SOS immediately
  void _triggerSOSNow() {
    if (!_emergencySent) {
      _timer.cancel();
      _countdown = 0;
      _sendEmergency();
      _emergencySent = true;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    if (_isRecording) {
      _recordingTimer.cancel();
    }
    _audioRecorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red,
      appBar: AppBar(
        title: const Text('EMERGENCY SOS'),
        backgroundColor: Colors.red.shade900,
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: _showSavedRecordings,
            tooltip: 'View saved recordings',
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              size: 100,
              color: Colors.white,
            ),
            const SizedBox(height: 20),
            const Text(
              'SOS COUNTDOWN',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 40),
            if (!_emergencySent) ...[
              // Circular countdown timer
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.shade800,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: Center(
                  child: Text(
                    '$_countdown',
                    style: const TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Emergency will be sent in seconds',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _triggerSOSNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  'SEND NOW',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _cancelEmergency,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  'CANCEL SOS',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ] else if (_isRecording) ...[
              Text(
                'Recording audio: $_recordingCountdown seconds remaining',
                style: const TextStyle(fontSize: 18, color: Colors.white),
              ),
            ] else if (_recordingComplete) ...[
              const Text(
                'Emergency alert sent successfully',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
              const SizedBox(height: 40),
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: _togglePlayback,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 15,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _audioRecorder.isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _audioRecorder.isPlaying
                                  ? 'PAUSE RECORDING'
                                  : 'PLAY RECORDING',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 15,
                          ),
                        ),
                        child: const Text(
                          'RETURN',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _showSavedRecordings,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 15,
                      ),
                    ),
                    child: const Text(
                      'VIEW ALL RECORDINGS',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
