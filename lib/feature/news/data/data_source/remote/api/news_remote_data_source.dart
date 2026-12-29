import 'package:news_app/feature/news/data/model/news_article_model.dart';

abstract class NewsRemoteDataSource {
  Future<List<NewsArticleModel>> getNewsArticles(String query);

  Future<NewsResponseModel> getNewsPaging({
    required int pageSize,
    required int page,
  });
}
