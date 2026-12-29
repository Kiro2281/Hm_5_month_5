import 'package:news_app/feature/news/domain/entity/news_article_entity.dart';
import 'package:news_app/feature/news/data/model/news_article_model.dart';

abstract class NewsRepo {
  Future<List<NewsArticleModel>> getNewsArticles(String query);

  Future<NewsResponseEntity> getNewsPaging({
    required int pageSize,
    required int page,
  });
}

class NewsRequestException implements Exception {
  const NewsRequestException(this.message);

  final String message;
}
