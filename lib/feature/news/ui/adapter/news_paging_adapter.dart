import 'package:injectable/injectable.dart';
import 'package:news_app/feature/news/domain/entity/news_article_entity.dart';
import 'package:news_app/feature/news/domain/repo/news_repo.dart';
import 'package:paging_view/paging_view.dart';

@injectable
class NewsPagingAdapter extends DataSource<int, NewsArticleEntity> {
  static const int pageSize = 20;
  static const int firstPage = 1;

  final NewsRepo newsRepository;

  NewsPagingAdapter({required this.newsRepository})
    : super(errorPolicy: const {LoadErrorPolicy.ignoreAppend});

  @override
  Future<LoadResult<int, NewsArticleEntity>> load(
    LoadAction<int> action,
  ) async {
    return switch (action) {
      // При открытии экрана и обновлении свайпом.
      Refresh() => _getData(firstPage),
      // При открытии следующей страницы.
      Append(:final key) => _getData(key),
      Prepend() => const None(),
    };
  }

  Future<LoadResult<int, NewsArticleEntity>> _getData(int page) async {
    try {
      final NewsResponseEntity newsResponseEntity = await newsRepository
          .getNewsPaging(pageSize: pageSize, page: page);

      final int loadedCount =
          ((page - 1) * pageSize) + newsResponseEntity.articles.length;

      final bool hasMoreData =
          newsResponseEntity.articles.isNotEmpty &&
          page < 5 &&
          loadedCount < newsResponseEntity.totalResults;

      int? nextPage;
      if (hasMoreData) {
        nextPage = page + 1;
      }
      return Success(
        page: PageData(data: newsResponseEntity.articles, appendKey: nextPage),
      );
    } catch (e) {
      return Failure(error: e);
    }
  }
}
