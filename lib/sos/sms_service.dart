import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';

class SMSService {
  // List of emergency contact phone numbers
  static final List<String> emergencyContacts = [
    "+918983468521",
    "+919682590801",
    "+919322675740",
  ];

  // Request necessary permissions for location
  static Future<bool> requestPermissions() async {
    bool permissionsGranted = true;

    // Request location permission
    var locationStatus = await Permission.location.request();
    if (locationStatus.isDenied || locationStatus.isPermanentlyDenied) {
      print("❌ Location permission denied");
      permissionsGranted = false;

      if (locationStatus.isPermanentlyDenied) {
        print("❌ Location permission permanently denied. Opening settings.");
        openAppSettings(); // Open app settings for manual permission
      }
    } else {
      print("✅ Location permission granted");
    }

    // Request SMS permission if on Android
    var smsStatus = await Permission.sms.request();
    if (smsStatus.isDenied || smsStatus.isPermanentlyDenied) {
      print("❌ SMS permission denied");
      permissionsGranted = false;
    } else {
      print("✅ SMS permission granted");
    }

    return permissionsGranted;
  }

  // Get current location
  static Future<Position?> getCurrentLocation() async {
    try {
      // Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print("❌ Location services are disabled");
        return null;
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print("❌ Location permission denied");
          return null;
        }
      }

      // Permission permanently denied
      if (permission == LocationPermission.deniedForever) {
        print("❌ Location permissions permanently denied");
        return null;
      }

      // Get current position
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print("❌ Error getting location: $e");
      return null;
    }
  }

  // Send SOS SMS with location
  static Future<bool> sendSOSMessage() async {
    try {
      // Get current location
      Position? position = await getCurrentLocation();
      if (position == null) {
        print("❌ Could not get location for SMS");
        return false;
      }

      // Create SOS message with location
      String message =
          "🚨 SOS! I need help. My location: "
          "https://maps.google.com/?q=${position.latitude},${position.longitude}";

      // Join phone numbers with semicolon (;), encode properly
      String recipientList = Uri.encodeComponent(emergencyContacts.join(";"));

      // Encode message properly
      String encodedMessage = Uri.encodeComponent(message);

      // Create SMS intent
      String smsUrl = "sms:$recipientList?body=$encodedMessage";

      Uri uri = Uri.parse(smsUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return true;
      } else {
        print("❌ Could not launch SMS app");
        return false;
      }
    } catch (e) {
      print("❌ Error sending SMS: $e");
      return false;
    }
  }
}
