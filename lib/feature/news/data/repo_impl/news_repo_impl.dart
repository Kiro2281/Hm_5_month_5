import 'package:news_app/feature/news/domain/entity/news_article_entity.dart';
import 'package:injectable/injectable.dart';
import 'package:news_app/feature/news/data/data_source/remote/api/news_remote_data_source.dart';
import 'package:news_app/feature/news/data/model/news_article_model.dart';
import 'package:news_app/feature/news/domain/repo/news_repo.dart';

@LazySingleton(as: NewsRepo)
class NewsRepoImpl implements NewsRepo {
  const NewsRepoImpl({required this.dataSource});

  final NewsRemoteDataSource dataSource;

  @override
  Future<List<NewsArticleModel>> getNewsArticles(String query) async {
    return await dataSource.getNewsArticles(query);
  }

  @override
  Future<NewsResponseEntity> getNewsPaging({
    required int pageSize,
    required int page,
  }) async {
    final result = await dataSource.getNewsPaging(
      pageSize: pageSize,
      page: page,
    );
    return result.transform();
  }
}
