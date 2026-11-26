import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class EmergencyContactsPage extends StatefulWidget {
  const EmergencyContactsPage({super.key});

  @override
  EmergencyContactsPageState createState() => EmergencyContactsPageState();
}

class EmergencyContactsPageState extends State<EmergencyContactsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<Map<String, String>> emergencyContacts = [];

  @override
  void initState() {
    super.initState();
    _fetchEmergencyContacts();
  }

  Future<void> _fetchEmergencyContacts() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final docSnapshot =
            await _firestore.collection('users').doc(user.uid).get();

        if (docSnapshot.exists) {
          final data = docSnapshot.data();
          if (data?['emergencyContacts'] != null) {
            setState(() {
              emergencyContacts = List<Map<String, String>>.from(
                (data!['emergencyContacts'] as List).map(
                  (contact) => {
                    'name': contact['name'] as String? ?? '',
                    'phone': contact['phone'] as String? ?? '',
                  },
                ),
              );
            });
          }
        }
      }
    } catch (e) {
      print('Error fetching emergency contacts: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load emergency contacts: $e')),
      );
    }
  }

  Future<void> _saveEmergencyContacts() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'emergencyContacts': emergencyContacts,
        });
      }
    } catch (e) {
      print('Error saving emergency contacts: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save emergency contacts: $e')),
      );
    }
  }

  void _showContactDialog({int? index}) {
    String name = index != null ? emergencyContacts[index]["name"] ?? "" : "";
    String phone = index != null ? emergencyContacts[index]["phone"] ?? "" : "";

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(index == null ? "Add Emergency Contact" : "Edit Contact"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: "Name"),
                controller: TextEditingController(text: name),
                onChanged: (value) => name = value,
              ),
              TextField(
                decoration: const InputDecoration(labelText: "Phone Number"),
                keyboardType: TextInputType.phone,
                controller: TextEditingController(text: phone),
                onChanged: (value) => phone = value,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                if (name.isNotEmpty && phone.isNotEmpty) {
                  setState(() {
                    if (index == null) {
                      emergencyContacts.add({"name": name, "phone": phone});
                    } else {
                      emergencyContacts[index] = {"name": name, "phone": phone};
                    }
                  });
                  _saveEmergencyContacts(); // Save to Firestore
                  Navigator.pop(context);
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _deleteContact(int index) {
    setState(() {
      emergencyContacts.removeAt(index);
    });
    _saveEmergencyContacts(); // Save to Firestore after deletion
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Emergency Contacts")),
      body: Column(
        children: [
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => _showContactDialog(),
            child: const Text("Add Emergency Contact"),
          ),
          Expanded(
            child:
                emergencyContacts.isEmpty
                    ? const Center(child: Text("No emergency contacts added."))
                    : ListView.builder(
                      itemCount: emergencyContacts.length,
                      itemBuilder: (context, index) {
                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.person,
                              color: Colors.green,
                            ),
                            title: Text(emergencyContacts[index]["name"] ?? ""),
                            subtitle: Text(
                              emergencyContacts[index]["phone"] ?? "",
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                  ),
                                  onPressed:
                                      () => _showContactDialog(index: index),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => _deleteContact(index),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
