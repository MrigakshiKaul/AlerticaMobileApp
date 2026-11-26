import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Toggle states for each setting
  Map<String, bool> settings = {
    'Silent Mode Activation': false,
    'Panic Button (SoS)': false,
    'Live location tracking': false,
    'Real-Time Audio and Video footage': false,
    'Anomaly Detection': false,
    'False Alarm Retrieval': false,
    'Geofencing Zones': false,
    'Audio Alerts': false,
    'Vibration Alerts': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back arrow button
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 8.0),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),

            const SizedBox(height: 10),

            // Title
            const Center(
              child: Text(
                'Safety Settings',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Subtitle
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'INSTANT ALERTS WARNINGS AND INDICATORS\nWHEN APPROACHING DANGER ZONES IN REAL TIME.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  letterSpacing: 0.5,
                ),
              ),
            ),

            const SizedBox(height: 16),

            const Divider(thickness: 1),

            // Settings List
            Expanded(
              child: ListView(
                children: settings.keys.map((setting) {
                  return SwitchListTile(
                    title: Text(
                      setting,
                      style: const TextStyle(fontSize: 14),
                    ),
                    value: settings[setting]!,
                    onChanged: (bool value) {
                      setState(() {
                        settings[setting] = value;
                      });
                    },
                    activeColor: Colors.purple.shade400,
                    inactiveThumbColor: Colors.grey.shade300,
                    inactiveTrackColor: Colors.grey.shade200,
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
