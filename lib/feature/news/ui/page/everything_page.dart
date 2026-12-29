import 'package:auto_route/auto_route.dart';
import 'package:news_app/core/router/app_router.gr.dart';
import 'package:material_ui/material_ui.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/feature/news/ui/adapter/news_paging_adapter.dart';
import 'package:news_app/feature/news/ui/widgets/everything_news_card.dart';
import 'package:paging_view/paging_view.dart';

class EveryThingPage extends StatefulWidget {
  const EveryThingPage({super.key});

  @override
  State<EveryThingPage> createState() => _EveryThingPageState();
}

class _EveryThingPageState extends State<EveryThingPage> {
  late final NewsPagingAdapter pagingAdapter;

  bool _appendFailed = false;

  @override
  void initState() {
    super.initState();
    pagingAdapter = getIt<NewsPagingAdapter>();
    pagingAdapter.onLoadFinished = (action, result) {
      if (!mounted) return;
      final failed = action is Append && result is Failure;
      if (_appendFailed != failed) setState(() => _appendFailed = failed);
    };
  }

  @override
  void dispose() {
    pagingAdapter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F8),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: pagingAdapter.refresh,
          child: PagingList.separated(
            dataSource: pagingAdapter,
            autoLoadAppend: !_appendFailed,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
            physics: const AlwaysScrollableScrollPhysics(),
            initialLoadingWidget: const Center(
              child: CircularProgressIndicator.adaptive(),
            ),
            emptyWidget: const Center(child: Text('Нет данных')),
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            appendLoadingWidget: const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: CircularProgressIndicator.adaptive(),
              ),
            ),
            errorBuilder: (_, error, _) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Не удалось загрузить новости'),
                  TextButton(
                    onPressed: pagingAdapter.refresh,
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            ),
            builder: (context, newsEntity, index) {
              final tag = ('everything', index, newsEntity);
              final card = GestureDetector(
                onTap: () => context.router.root.push(
                  NewsDetailsRoute(article: newsEntity, coverTag: tag),
                ),
                child: EverythingNewsCard(article: newsEntity, coverTag: tag),
              );
              if (!_appendFailed ||
                  index != pagingAdapter.notifier.values.length - 1) {
                return card;
              }
              return Column(
                children: [
                  card,
                  const SizedBox(height: 12),
                  const Text('Не удалось загрузить следующую страницу'),
                  TextButton(
                    onPressed: pagingAdapter.append,
                    child: const Text('Повторить'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
