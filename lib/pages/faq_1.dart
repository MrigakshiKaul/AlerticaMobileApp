import 'package:flutter/material.dart';
import 'volunteers_page.dart'; // Import Volunteers Page
import 'success_stories_page.dart'; // Import Success Stories Page
import 'faq_page.dart'; // Import additional FAQ page if needed

class CommunitySection extends StatelessWidget {
  const CommunitySection({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            "Join a Community",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Wrap(
            alignment: WrapAlignment.start,
            spacing: 15,
            runSpacing: 15,
            children: [
              _buildCommunityButton("Community Forums", screenWidth, context),
              _buildCommunityButton("Success Stories", screenWidth, context, isSuccessStory: true),
              _buildCommunityButton("Volunteer", screenWidth, context, isVolunteer: true),
              _buildCommunityButton("FAQ", screenWidth, context, isFAQ: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCommunityButton(String title, double screenWidth, BuildContext context,
      {bool isSuccessStory = false, bool isVolunteer = false, bool isFAQ = false}) {
    double cardWidth = (screenWidth - 32 - 30) / 3;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => isSuccessStory
                ? SuccessStoriesPage()
                : isVolunteer
                    ? VolunteersPage()
                    : isFAQ
                        ? FAQPage()
                        : Placeholder(),
          ),
        );
      },
      child: Container(
        width: cardWidth,
        height: 160,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(50),
              blurRadius: 5,
              spreadRadius: 2,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundImage: AssetImage("assets/profile_placeholder.jpeg"),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}