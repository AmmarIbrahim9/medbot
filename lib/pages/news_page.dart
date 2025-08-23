// pages/news_page.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/news_article.dart';
import '../services/auth_service.dart';
import '../services/news_services.dart';
import '../widgets/article_card.dart';
import '../widgets/article_dialog.dart';
import 'login_page.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  _NewsPageState createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  late Future<List<NewsArticle>> _articles;
  List<NewsArticle> allArticles = [];
  final int pageSize = 10;
  int currentPage = 1;
  String currentSearchQuery = 'health';
  final TextEditingController _searchController = TextEditingController();
  final NewsService _newsService = NewsService();

  @override
  void initState() {
    super.initState();
    _fetchArticles();
    _searchController.addListener(() => _handleSearch());
  }

  Future<void> _fetchArticles({bool isSearch = false}) async {
    List<NewsArticle> newArticles = isSearch
        ? await _newsService.searchArticles(currentSearchQuery, pageSize, currentPage)
        : await _newsService.fetchArticles('health', pageSize, currentPage);

    if (mounted) {
      setState(() {
        allArticles = isSearch ? newArticles : [...allArticles, ...newArticles];
        currentPage++;
      });
    }
  }

  void _handleSearch() {
    String searchTerm = _searchController.text.trim();
    if (searchTerm.isNotEmpty && searchTerm != currentSearchQuery) {
      setState(() {
        currentSearchQuery = searchTerm;
        currentPage = 1; // Reset page for new search
        allArticles.clear(); // Clear old articles to show new search results
      });
      _fetchArticles(isSearch: true);
    }
  }

  void _showArticleDialog(NewsArticle article) async {
    String? content = await _newsService.fetchArticleContent(article.url);
    showDialog(
      context: context,
      builder: (BuildContext context) => ArticleDialog(article: article, content: content),
    );
  }

  void _signOut(BuildContext context) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "MEDBOT",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent, // Makes the AppBar transparent
        elevation: 0, // Removes shadow for a flat look
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue[800]!, Colors.blue[900]!], // Navy blue gradient
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white), // Set icon color to white
            onPressed: () => _signOut(context),
            tooltip: 'Logout', // Optional tooltip
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8.0,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search articles...',
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                          },
                          color: Colors.grey,
                        ),
                        filled: true,
                        fillColor: Colors.transparent,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 70.0), // Add bottom padding for button
                itemCount: allArticles.length,
                itemBuilder: (context, index) {
                  final article = allArticles[index];
                  return ArticleCard(
                    article: article,
                    onViewFullArticle: () => _showArticleDialog(article),
                  );
                },
              ),
            ),
            Container(
              color: Colors.transparent,
              padding: const EdgeInsets.only(bottom: 10.0),
              child: TextButton(
                onPressed: () => _fetchArticles(isSearch: currentSearchQuery.isNotEmpty),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    side: BorderSide(color: Colors.blue[900]!.withOpacity(0.6)),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 24.0),
                ),
                child: Text(
                  'Load More Articles',
                  style: TextStyle(
                    color: Colors.blue[900],
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
