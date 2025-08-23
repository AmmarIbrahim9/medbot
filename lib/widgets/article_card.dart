// widgets/article_card.dart
import 'package:flutter/material.dart';
import '../models/news_article.dart';
class ArticleCard extends StatelessWidget {
  final NewsArticle article;
  final Function onViewFullArticle;

  const ArticleCard({
    Key? key,
    required this.article,
    required this.onViewFullArticle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [
            Colors.blue[50]!,
            Colors.white,
            Colors.blue[50]!.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.09),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => onViewFullArticle(),
          splashColor: Colors.blue.withOpacity(0.13),
          highlightColor: Colors.blue.withOpacity(0.06),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image with overlay and medical icon
              Stack(
                children: [
                  if (article.urlToImage.isNotEmpty)
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                      child: Image.network(
                        article.urlToImage,
                        fit: BoxFit.cover,
                        height: 210,
                        width: double.infinity,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return Container(
                            height: 210,
                            decoration: BoxDecoration(
                              color: Colors.blueGrey[50],
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.blueGrey[50],
                          height: 210,
                          child: const Center(
                            child: Icon(Icons.medical_services, color: Colors.blue, size: 60),
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 210,
                      decoration: BoxDecoration(
                        color: Colors.blueGrey[50],
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                      ),
                      child: const Center(
                        child: Icon(Icons.medical_services, size: 60, color: Colors.blue),
                      ),
                    ),
                  // Gradient overlay
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.blue.withOpacity(0.13),
                            Colors.white.withOpacity(0.07),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                  // Medical icon overlay (top left)
                  Positioned(
                    top: 18,
                    left: 18,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.10),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Icon(Icons.local_hospital_rounded, color: Colors.blue[700], size: 26),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0D1333),
                        letterSpacing: 0.1,
                        height: 1.2,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      article.description,
                      style: const TextStyle(
                        fontSize: 16.5,
                        color: Color(0xFF374151),
                        height: 1.55,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (article.publishedAt != null)
                      Row(
                        children: [
                          Icon(Icons.access_time_rounded, size: 17, color: Colors.blue[300]),
                          const SizedBox(width: 6),
                          Text(
                            article.publishedAt.toString().substring(0, 10),
                            style: TextStyle(
                              fontSize: 13.5,
                              color: Colors.blue[700],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    AnimatedScale(
                      scale: 1.0,
                      duration: const Duration(milliseconds: 250),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                        onPressed: () => onViewFullArticle(),
                        child: Row(
                          children: const [
                            Text('Read'),
                            SizedBox(width: 7),
                            Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
