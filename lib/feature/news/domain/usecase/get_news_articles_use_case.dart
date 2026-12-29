import 'package:news_app/core/util/transformable.dart';
import 'package:injectable/injectable.dart';
import 'package:news_app/feature/news/data/model/news_article_model.dart';
import 'package:news_app/feature/news/domain/entity/news_article_entity.dart';
import 'package:news_app/feature/news/domain/repo/news_repo.dart';

@LazySingleton()
class GetNewsArticlesUseCase {
  const GetNewsArticlesUseCase({required this.repo});

  final NewsRepo repo;

  Future<List<NewsArticleEntity>> call(String query) async {
    final List<NewsArticleModel> list = await repo.getNewsArticles(query);

    return list.transform();
  }
}
