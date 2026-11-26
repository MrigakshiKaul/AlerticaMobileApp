import 'package:flutter/material.dart';
import 'package:my_app/main.dart'; // ✅ Use the correct project name

void main() {
  runApp(const AlerticaApp()); // ✅ Use AlerticaApp
}

class FAQPage extends StatelessWidget {
  const FAQPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(primarySwatch: Colors.pink),
      home: const SafetyAlertScreen(),
    );
  }
}

class SafetyAlertScreen extends StatelessWidget {
  const SafetyAlertScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Alertica!! - Know Us',
          style: TextStyle(
            fontSize: 28, // Font size
            fontWeight: FontWeight.bold, // Text weight
            color: Colors.black, // Text color
            letterSpacing: 1.2, // Spacing between letters
            fontFamily: 'Roboto', // Font family
          ),
        ),
        backgroundColor: const Color(0xFF50C878), // AppBar background color
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSystemStatusCard(context),
            const Divider(height: 40),
            _buildYouMatterSection(),
            const SizedBox(height: 24),
            _buildFeatureCard(
              icon: Icons.warning_amber_rounded,
              title: 'Anomaly Detection',
              subtitle:
                  'Simply activate the alarm by shouting for help, instantly alerts authorities through anomaly detection if not deactivated within 20 seconds.',
            ),
            const SizedBox(height: 16),
            _buildFeatureCard(
              icon: Icons.video_camera_back_rounded,
              title: 'Audio&Video',
              subtitle:
                  'After anomaly detection the audio recording and video footage of the victim\'s camera will automatically be sent to the authorities along with the live location.',
            ),
            Column(
              children: [
                const SizedBox(height: 16),
                _buildFeatureCard(
                  icon: Icons.help_center_rounded,
                  title: 'FAQ',
                  subtitle:
                      'Click here to check frequently asked questions and concerns about the application.',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => FAQPage()),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemStatusCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.asset(
          'assets/faq.jpeg', // Replace with your asset path
          fit:
              BoxFit
                  .cover, // To ensure the image covers the container while maintaining aspect ratio
          height:
              MediaQuery.of(context).size.height *
              0.3, // Adjust height based on screen size (40% of screen height)
          width:
              double
                  .infinity, // Ensures the image takes the full width of the container
        ),
      ),
    );
  }

  Widget _buildYouMatterSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF50C878),
        borderRadius: BorderRadius.circular(12),
      ), // Fixed missing parenthesis here
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'You Matter',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('Premium ID: 1344295024', style: TextStyle(color: Colors.black)),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, size: 32, color: const Color(0xFF355E3B)),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF355E3B),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: const Color.fromARGB(255, 0, 0, 0),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.pink[400]),
            ],
          ),
        ),
      ),
    );
  }
}
