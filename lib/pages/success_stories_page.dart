import 'package:flutter/material.dart';

class SuccessStoriesPage extends StatelessWidget {
  const SuccessStoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Success Stories"),
        backgroundColor: Colors.deepPurple, // Adding a theme color
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSuccessStory(context, "Overcoming Domestic Abuse", "Sarah Thompson", "Sarah found the courage to leave an abusive relationship and start a new life. With the help of a local support group, she regained her confidence and is now helping other women in similar situations."),
          _buildSuccessStory(context, "Breaking Barriers in STEM", "Dr. Ananya Kapoor", "Dr. Kapoor was told that women do not belong in science. She defied all odds, became a leading AI researcher, and now mentors young girls to pursue careers in technology."),
          _buildSuccessStory(context, "From Fear to Empowerment", "Maria Gonzalez", "Maria once felt unsafe walking alone at night. She joined a self-defense program and is now an instructor, empowering women with the skills to protect themselves."),
          _buildSuccessStory(context, "Fighting Workplace Discrimination", "Emily Carter", "Emily took legal action against gender-based discrimination in her workplace. Her case led to new policies ensuring equal pay and opportunities for women."),
          _buildSuccessStory(context, "Championing Women's Rights", "Aisha Mohammed", "Aisha founded an NGO that fights for women's rights, providing legal aid to victims of domestic abuse and advocating for policy changes."),
          _buildSuccessStory(context, "Overcoming Child Marriage", "Neha Patel", "Neha escaped a forced child marriage, pursued her education, and now works to help other girls avoid the same fate."),
          _buildSuccessStory(context, "Self-Defense Advocate", "Jessica Lee", "After surviving an assault, Jessica trained in self-defense and now conducts free workshops to empower women with safety skills."),
          _buildSuccessStory(context, "Leading in Politics", "Carla Mendes", "Carla became the first woman mayor in her town, fighting for women's safety and empowerment through legislative reforms."),
          _buildSuccessStory(context, "Transforming Lives Through Education", "Fatima Ahmed", "Fatima started a school for girls in her rural village, ensuring access to education that was previously denied to them."),
          _buildSuccessStory(context, "Surviving and Thriving", "Lina Rodriguez", "Lina, a survivor of trafficking, now works with organizations that help rehabilitate and empower other survivors."),
        ],
      ),
    );
  }

  Widget _buildSuccessStory(BuildContext context, String title, String author, String content) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text("by $author"),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SuccessStoryDetailPage(title: title, author: author, content: content),
            ),
          );
        },
      ),
    );
  }
}

class SuccessStoryDetailPage extends StatelessWidget {
  final String title;
  final String author;
  final String content;

  const SuccessStoryDetailPage({super.key, required this.title, required this.author, required this.content});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "by $author",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              content,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
