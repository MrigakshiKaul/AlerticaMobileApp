import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'news_service.dart';

class NewsSection extends StatefulWidget {
  const NewsSection({super.key});

  @override
  NewsSectionState createState() => NewsSectionState();
}

class NewsSectionState extends State<NewsSection> {
  late Future<List<dynamic>> _newsArticles;
  final Map<int, bool> _likedArticles = {};
  final Map<int, List<String>> _comments = {};

  @override
  void initState() {
    super.initState();
    _newsArticles = NewsService().fetchWomenSafetyNews();
  }

  void _toggleLike(int index) {
    setState(() {
      _likedArticles[index] = !(_likedArticles[index] ?? false);
    });
  }

  void _addComment(int index) {
    TextEditingController commentController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add a Comment"),
          content: TextField(
            controller: commentController,
            decoration: const InputDecoration(hintText: "Enter your comment"),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _comments.putIfAbsent(index, () => []).add(commentController.text);
                });
                Navigator.pop(context);
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  void _shareArticle(String title, String url) {
    Share.share("Check out this news: $title - $url");
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _newsArticles,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("No relevant news found"));
        }

        final articles = snapshot.data!;
        return Column(
          children: articles.asMap().entries.map((entry) {
            int index = entry.key;
            var article = entry.value;
            bool isLiked = _likedArticles[index] ?? false;
            String formattedDate = (article["publishedAt"] ?? "No Date")
                .toString()
                .replaceAll("T", " ");

            return Card(
              margin: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: const Icon(Icons.article),
                    title: Text(article["title"] ?? "No Title"),
                    subtitle: Text(formattedDate),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      article["description"] ?? "No description available",
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  Image.network(
                    article["image"] ?? "https://example.com/default_news.png",
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Image.asset("assets/default_news.png");
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.thumb_up,
                            color: isLiked ? Colors.purple : Colors.grey,
                          ),
                          onPressed: () => _toggleLike(index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.comment),
                          onPressed: () => _addComment(index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.share),
                          onPressed: () => _shareArticle(
                            article["title"] ?? "No Title",
                            article["url"] ?? "",
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_comments[index] != null && _comments[index]!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _comments[index]!
                            .map((comment) => Text("- $comment"))
                            .toList(),
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
