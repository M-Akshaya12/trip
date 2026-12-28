import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class RSSPage extends StatefulWidget {
  const RSSPage({super.key});

  @override
  State<RSSPage> createState() => _RSSPageState();
}

class _RSSPageState extends State<RSSPage> {
  List articles = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchNews();
  }

  Future<void> fetchNews() async {
    try {
      final url = Uri.parse(
        'https://api.rss2json.com/v1/api.json'
        '?rss_url=https://news.google.com/rss/search'
        '?q=travel&hl=en-IN&gl=IN&ceid=IN:en',
      );

      final response = await http.get(url);
      final data = jsonDecode(response.body);

      if (!mounted) return;

      setState(() {
        articles = data['items'] ?? [];
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  Future<void> openNews(String link) async {
    final uri = Uri.parse(link);

    await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel News'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : articles.isEmpty
              ? const Center(
                  child: Text('No travel news available'),
                )
              : ListView.builder(
                  itemCount: articles.length,
                  itemBuilder: (context, index) {
                    final article = articles[index];

                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        leading: const Icon(
                          Icons.newspaper,
                          color: Colors.blue,
                        ),
                        title: Text(
                          article['title'] ?? 'Travel News',
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                        ),
                        onTap: () {
                          openNews(article['link']);
                        },
                      ),
                    );
                  },
                ),
    );
  }
}