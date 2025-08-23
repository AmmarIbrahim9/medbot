// services/news_service.dart
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/news_article.dart';
import 'package:html/parser.dart' as html_parser;

class NewsService {
  static const String apiKey = '715c96d189954291a07e60371df49d30';
  static const String baseUrl = 'https://newsapi.org/v2/everything';

  Future<List<NewsArticle>> fetchArticles(String query, int pageSize,
      int page) async {
    final response = await http.get(Uri.parse(
        '$baseUrl?q=$query&apiKey=$apiKey&pageSize=$pageSize&page=$page'));

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      List<dynamic> articlesJson = jsonResponse['articles'];

      return articlesJson
          .map((article) => NewsArticle.fromJson(article))
          .where((article) =>
      article.title.isNotEmpty &&
          article.description.isNotEmpty &&
          article.urlToImage.isNotEmpty &&
          !article.title.toLowerCase().contains('removed') &&
          !article.description.toLowerCase().contains('removed'))
          .toList();
    } else {
      throw Exception('Failed to load health news');
    }
  }

  Future<List<NewsArticle>> searchArticles(String searchQuery, int pageSize,
      int page) async {
    final response = await http.get(Uri.parse(
        '$baseUrl?q=$searchQuery&apiKey=$apiKey&pageSize=$pageSize&page=$page'));

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      List<dynamic> articlesJson = jsonResponse['articles'];

      return articlesJson
          .map((article) => NewsArticle.fromJson(article))
          .where((article) =>
      article.title.isNotEmpty &&
          article.description.isNotEmpty &&
          article.urlToImage.isNotEmpty &&
          !article.title.toLowerCase().contains('removed') &&
          !article.description.toLowerCase().contains('removed'))
          .toList();
    } else {
      throw Exception('Failed to load searched articles');
    }
  }


  Future<String?> fetchArticleContent(String url) async {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final document = html_parser.parse(response.body);
      final content = document.querySelector('article')?.outerHtml;
      return """
        <style>
            body {
                font-family: 'Inter', 'Segoe UI', Arial, sans-serif;
                line-height: 1.7;
                margin: 0;
                padding: 0;
                background: linear-gradient(135deg, #e0e7ff 0%, #f8fafc 100%);
                color: #23272f;
            }
            .container {
                max-width: 100vw;
                margin: 0 auto;
                padding: 20px 8px 32px 8px;
                background: #fff;
                border-radius: 18px 18px 0 0;
                box-shadow: 0 4px 24px rgba(60, 72, 88, 0.10);
                min-height: 100vh;
            }
            article {
                margin: 0;
            }
            h1, h2, h3 {
                color: #1a2233;
                margin-top: 0;
                margin-bottom: 14px;
                border-bottom: 2px solid #6366f1;
                padding-bottom: 4px;
                letter-spacing: -0.5px;
                font-weight: 700;
            }
            h1 { font-size: 2rem; }
            h2 { font-size: 1.4rem; }
            h3 { font-size: 1.15rem; }
            p {
                color: #3a3f4b;
                margin-bottom: 16px;
                text-align: justify;
                font-size: 1.05rem;
            }
            img {
                display: block;
                max-width: 100%;
                height: auto;
                border-radius: 14px;
                box-shadow: 0 2px 10px rgba(99, 102, 241, 0.10);
                margin: 22px auto;
            }
            a {
                color: #6366f1;
                text-decoration: underline;
                font-weight: 500;
                transition: color 0.2s;
            }
            blockquote {
                color: #6366f1;
                font-style: italic;
                margin: 20px 0;
                padding: 14px 18px;
                border-left: 4px solid #6366f1;
                background: #eef2ff;
                border-radius: 8px;
            }
            ul, ol {
                margin: 14px 0 14px 18px;
                padding-left: 14px;
            }
            li {
                margin-bottom: 8px;
                font-size: 1.03rem;
            }
            code, pre {
                background: #f1f5f9;
                color: #d6336c;
                border-radius: 6px;
                padding: 2px 6px;
                font-family: 'Fira Mono', monospace;
                font-size: 0.97em;
            }
            pre {
                display: block;
                padding: 12px;
                overflow-x: auto;
                margin: 18px 0;
            }
            /* Mobile-first adjustments */
            @media (max-width: 600px) {
                .container {
                    padding: 10px 2vw 24px 2vw;
                    border-radius: 0;
                    min-height: 100vh;
                }
                h1 { font-size: 1.35rem; }
                h2 { font-size: 1.13rem; }
                h3 { font-size: 1.01rem; }
                p, li {
                    font-size: 0.98rem;
                }
                img {
                    margin: 16px auto;
                    border-radius: 10px;
                }
                blockquote {
                    padding: 10px 10px;
                    font-size: 0.98rem;
                }
            }
        </style>
        <div class="container">
            $content
        </div>
        """;
    } else {
      throw Exception('Failed to load article content');
    }
  }



}

