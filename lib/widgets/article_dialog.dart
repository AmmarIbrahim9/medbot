// widgets/article_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import '../models/news_article.dart';

class ArticleDialog extends StatelessWidget {
  final NewsArticle article;
  final String? content;

  const ArticleDialog({Key? key, required this.article, this.content}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.transparent,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
            tooltip: 'Close',
          ),
          title: Text(
            article.title,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Scrollbar(
              thumbVisibility: true,
              child: SingleChildScrollView(
                child: Html(
                  data: content ?? '<p>Content not available</p>',
                  style: {
                    "body": Style(
                      fontSize: FontSize(18.0),
                      color: Colors.black87,
                      lineHeight: LineHeight(1.6),
                    ),
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
