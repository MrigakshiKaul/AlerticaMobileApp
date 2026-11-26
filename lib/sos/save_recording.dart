import 'package:flutter/material.dart';
import 'audio_recorder.dart';

class SavedRecordingsPage extends StatefulWidget {
  final List<String> recordings;

  const SavedRecordingsPage({super.key, required this.recordings});

  @override
  State<SavedRecordingsPage> createState() => _SavedRecordingsPageState();
}

class _SavedRecordingsPageState extends State<SavedRecordingsPage> {
  final AudioRecorder _audioHandler = AudioRecorder();
  bool _isPlaying = false;
  String? _currentlyPlaying;

  @override
  void initState() {
    super.initState();
    _audioHandler.initialize();
  }

  Future<void> _playRecording(String path) async {
    if (_currentlyPlaying == path) {
      await _stopPlayback();
      return;
    }

    await _audioHandler.playSpecificRecording(path);
    setState(() {
      _isPlaying = true;
      _currentlyPlaying = path;
    });

    // Update state when playback finishes
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!_audioHandler.isPlaying) {
        setState(() {
          _isPlaying = false;
          _currentlyPlaying = null;
        });
      }
    });
  }

  Future<void> _stopPlayback() async {
    await _audioHandler.stopPlayback();
    setState(() {
      _isPlaying = false;
      _currentlyPlaying = null;
    });
  }

  Future<void> _deleteRecording(String path) async {
    if (await _audioHandler.deleteRecording(path)) {
      setState(() {
        widget.recordings.remove(path);
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Recording deleted')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Error deleting recording')));
    }
  }

  @override
  void dispose() {
    _audioHandler.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Recordings'),
        backgroundColor: Colors.red.shade900,
      ),
      body:
          widget.recordings.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.music_note_outlined,
                      size: 80,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'No saved recordings',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ],
                ),
              )
              : ListView.builder(
                itemCount: widget.recordings.length,
                itemBuilder: (context, index) {
                  final path = widget.recordings[index];
                  final fileName = path.split('/').last;
                  // Extract date from filename (assuming format contains timestamp)
                  final dateStr =
                      fileName.contains('_')
                          ? fileName.split('_')[1].split('.')[0]
                          : 'Unknown';

                  // Try to convert timestamp to readable date
                  String formattedDate;
                  try {
                    final timestamp = int.parse(dateStr);
                    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
                    formattedDate =
                        '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}';
                  } catch (e) {
                    formattedDate = 'Recording $index';
                  }

                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    child: ListTile(
                      leading: Icon(
                        _currentlyPlaying == path
                            ? Icons.pause_circle
                            : Icons.play_circle,
                        color: Colors.red.shade800,
                        size: 36,
                      ),
                      title: Text(formattedDate),
                      subtitle: Text(fileName),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteRecording(path),
                      ),
                      onTap: () => _playRecording(path),
                    ),
                  );
                },
              ),
    );
  }
}
