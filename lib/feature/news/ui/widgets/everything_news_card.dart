import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:news_app/feature/news/domain/entity/news_article_entity.dart';
import 'package:news_app/feature/news/ui/widgets/sport_cover.dart';

class EverythingNewsCard extends StatelessWidget {
  const EverythingNewsCard({
    super.key,
    required this.article,
    required this.coverTag,
  });

  final Object coverTag;

  final NewsArticleEntity article;

  String _date(String value) {
    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}.${two(date.month)}.${date.year} · '
        '${two(date.hour)}:${two(date.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    const light = Color(0xFF666570);
    const placeholder = ColoredBox(
      color: Color(0xFFECEAF4),
      child: Center(child: Icon(Icons.newspaper, size: 48, color: light)),
    );
    final image = article.urlToImage;
    final uri = Uri.tryParse(image);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Hero(
            tag: coverTag,
            child: AspectRatio(
              aspectRatio: 1.94,
              child: switch (uri?.scheme) {
                'demo' => SportCover(imageUrl: image),
                'http' || 'https' => CachedNetworkImage(
                  imageUrl: image,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => placeholder,
                  errorWidget: (_, _, _) => placeholder,
                ),
                _ => placeholder,
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 13,
                      backgroundColor: Color(0xFFF1EDFA),
                      child: Icon(
                        Icons.person_outline,
                        size: 16,
                        color: Color(0xFF67538D),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        article.author,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: light,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      fit: FlexFit.loose,
                      child: Text(
                        _date(article.publishedAt),
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontSize: 12, color: light),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  article.title,
                  style: const TextStyle(
                    fontSize: 21,
                    height: 1.17,
                    letterSpacing: -0.35,
                    color: Color(0xFF19191E),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (article.description.trim().isNotEmpty)
                  _ArticleSection('ОПИСАНИЕ', article.description),
                if (article.content.trim().isNotEmpty)
                  _ArticleSection('СОДЕРЖАНИЕ', article.content),
                if (article.url.isNotEmpty) ...[
                  const Divider(height: 32, color: Color(0xFFEAE9EE)),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.link_rounded, size: 18, color: light),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          article.url,
                          style: const TextStyle(color: light, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleSection extends StatelessWidget {
  const _ArticleSection(this.heading, this.text);
  final String heading;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: Color(0xFF77767E),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: Color(0xFF414147),
            ),
          ),
        ],
      ),
    );
  }
}
