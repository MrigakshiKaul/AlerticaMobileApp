import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  _SignupPageState createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  // Firebase instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Page controllers
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Loading state
  bool _isLoading = false;

  // Personal Details Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  // Emergency Contacts Controllers
  final TextEditingController emergency1NameController =
      TextEditingController();
  final TextEditingController emergency1PhoneController =
      TextEditingController();
  final TextEditingController emergency2NameController =
      TextEditingController();
  final TextEditingController emergency2PhoneController =
      TextEditingController();

  // PIN Controller
  final TextEditingController pinController = TextEditingController();
  final TextEditingController confirmPinController = TextEditingController();

  // Validation methods
  bool _validatePersonalDetails() {
    return nameController.text.trim().isNotEmpty &&
        dobController.text.trim().isNotEmpty &&
        emailController.text.trim().isNotEmpty &&
        passwordController.text.trim().isNotEmpty &&
        phoneController.text.trim().isNotEmpty;
  }

  bool _validateEmergencyContacts() {
    return emergency1NameController.text.trim().isNotEmpty &&
        emergency1PhoneController.text.trim().isNotEmpty &&
        emergency2NameController.text.trim().isNotEmpty &&
        emergency2PhoneController.text.trim().isNotEmpty;
  }

  bool _validatePin() {
    return pinController.text.trim().isNotEmpty &&
        confirmPinController.text.trim().isNotEmpty &&
        pinController.text == confirmPinController.text &&
        pinController.text.length == 4;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // Method to move to next page
  void _nextPage() {
    if (_currentPage == 0 && !_validatePersonalDetails()) {
      _showErrorSnackBar('Please fill in all personal details');
      return;
    }

    if (_currentPage == 1 && !_validateEmergencyContacts()) {
      _showErrorSnackBar('Please fill in both emergency contacts');
      return;
    }

    if (_currentPage == 2 && !_validatePin()) {
      _showErrorSnackBar('Please enter a valid 4-digit PIN');
      return;
    }

    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Final submission
      _completeRegistration();
    }
  }

  // Method to go back to previous page
  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // Method to complete registration
  Future<void> _completeRegistration() async {
    // Set loading state
    setState(() {
      _isLoading = true;
    });

    try {
      // Create user with Firebase Authentication
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          );

      // Store additional user details in Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'name': nameController.text.trim(),
        'dateOfBirth': dobController.text.trim(),
        'email': emailController.text.trim(),
        'phoneNumber': phoneController.text.trim(),
        'emergencyContacts': [
          {
            'name': emergency1NameController.text.trim(),
            'phone': emergency1PhoneController.text.trim(),
          },
          {
            'name': emergency2NameController.text.trim(),
            'phone': emergency2PhoneController.text.trim(),
          },
        ],
        'pin':
            pinController.text
                .trim(), // Note: In production, use secure encryption
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Show success message
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Registration Successful!')));

      Navigator.of(context).pushReplacementNamed('/login_page');

      // Optionally navigate to another page after registration
      // Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => HomePage()));
    } on FirebaseAuthException catch (e) {
      // Handle specific Firebase authentication errors
      String errorMessage = 'Registration failed';
      if (e.code == 'weak-password') {
        errorMessage = 'The password is too weak';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'An account already exists with this email';
      }
      _showErrorSnackBar(errorMessage);
    } catch (e) {
      _showErrorSnackBar('An unexpected error occurred');
    } finally {
      // Reset loading state
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Sign Up'),
        centerTitle: true,
        leading:
            _currentPage > 0
                ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _previousPage,
                )
                : null,
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: [
                  // Page 1: Personal Details
                  _buildPersonalDetailsPage(border),

                  // Page 2: Emergency Contacts
                  _buildEmergencyContactsPage(border),

                  // Page 3: PIN Setup
                  _buildPinSetupPage(border),
                ],
              ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: _isLoading ? null : _nextPage,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            _currentPage == 2 ? 'Complete Registration' : 'Next',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ),
    );
  }

  // Existing page builder methods remain exactly the same
  Widget _buildPersonalDetailsPage(OutlineInputBorder border) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Personal Details',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: nameController,
            decoration: InputDecoration(
              labelText: 'Full Name',
              prefixIcon: const Icon(Icons.person_outline),
              border: border,
              focusedBorder: border,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: dobController,
            decoration: InputDecoration(
              labelText: 'Date of Birth',
              prefixIcon: const Icon(Icons.calendar_today),
              border: border,
              focusedBorder: border,
            ),
            onTap: () async {
              DateTime? pickedDate = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              );
              if (pickedDate != null) {
                dobController.text =
                    "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
              }
            },
          ),
          const SizedBox(height: 20),
          TextField(
            controller: emailController,
            decoration: InputDecoration(
              labelText: 'Email',
              prefixIcon: const Icon(Icons.email_outlined),
              border: border,
              focusedBorder: border,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              border: border,
              focusedBorder: border,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'Phone Number',
              prefixIcon: const Icon(Icons.phone_outlined),
              border: border,
              focusedBorder: border,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyContactsPage(OutlineInputBorder border) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Emergency Contacts',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'Add two emergency contacts who can be reached in case of an emergency',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: emergency1NameController,
            decoration: InputDecoration(
              labelText: 'Emergency Contact 1 Name',
              prefixIcon: const Icon(Icons.person_outline),
              border: border,
              focusedBorder: border,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: emergency1PhoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'Emergency Contact 1 Phone',
              prefixIcon: const Icon(Icons.phone_outlined),
              border: border,
              focusedBorder: border,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: emergency2NameController,
            decoration: InputDecoration(
              labelText: 'Emergency Contact 2 Name',
              prefixIcon: const Icon(Icons.person_outline),
              border: border,
              focusedBorder: border,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: emergency2PhoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'Emergency Contact 2 Phone',
              prefixIcon: const Icon(Icons.phone_outlined),
              border: border,
              focusedBorder: border,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinSetupPage(OutlineInputBorder border) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Set Up PIN',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'Create a 4-digit PIN for quick access to your account',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: pinController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Enter 4-Digit PIN',
              prefixIcon: const Icon(Icons.lock_outline),
              border: border,
              focusedBorder: border,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: confirmPinController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Confirm PIN',
              prefixIcon: const Icon(Icons.lock_outline),
              border: border,
              focusedBorder: border,
            ),
          ),
        ],
      ),
    );
  }
}
