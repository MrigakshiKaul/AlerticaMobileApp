import 'package:flutter/material.dart';
import 'dart:math';

class VolunteersPage extends StatelessWidget {
  const VolunteersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> names = [
      "Alice Johnson", "Sophia Martinez", "Emma Thompson", "Olivia Patel", "Ava Wilson",
      "Isabella Smith", "Mia Hernandez", "Charlotte Lee", "Amelia Brown", "Harper White"
    ];

    final List<String> designations = [
      "Crisis Counselor", "Legal Advisor", "Community Organizer", "Social Worker",
      "Self-Defense Trainer", "Emergency Responder", "Shelter Manager",
      "Therapist", "Advocacy Specialist", "Helpline Operator"
    ];

    final List<Map<String, String>> volunteers = List.generate(10, (index) {
      return {
        "name": names[index],
        "contact": "+91 975-01${Random().nextInt(90) + 10}",
        "designation": designations[index]
      };
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text("Volunteers"),
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: volunteers.length,
        itemBuilder: (context, index) {
          final volunteer = volunteers[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16.0),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundImage: AssetImage("assets/profile_placeholder.png"),
              ),
              title: Text(
                volunteer["name"]!,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              subtitle: Text("${volunteer["designation"]}\nContact: ${volunteer["contact"]}"),
              isThreeLine: true,
            ),
          );
        },
      ),
    );
  }
}
