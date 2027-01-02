import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/core/router/app_router.dart';
import 'package:news_app/core/router/app_router.gr.dart';
import 'package:news_app/core/services/shared_preferences_service.dart';
import 'package:news_app/feature/auth/domain/repo/auth_repo.dart';
import 'package:news_app/feature/news/ui/adapter/news_paging_adapter.dart';
import 'package:news_app/feature/news/ui/page/everything_page.dart';
import 'package:news_app/feature/news/ui/widgets/everything_news_card.dart';
import 'package:news_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _BrokenAuthRepo implements AuthRepo {
  @override
  Future<bool> auth(String login, String password) async => false;

  @override
  Future<void> logout() async => throw Exception('storage');
}

void main() {
  const saved = {
    'access_token': 'a',
    'refresh_token': 'b',
    'extra_key': 'also removed',
  };
  late Dio dio;
  late AppRouter router;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesService.onboardingKey: true,
    });
    FlutterSecureStorage.setMockInitialValues({...saved});
    await setupServiceLocator();
    addTearDown(getIt.reset);
    dio = getIt<Dio>();
    dio.options.headers.clear();
    router = getIt<AppRouter>();
  });

  Future<void> openTab(WidgetTester tester, String tab) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.defaultRouteNameTestValue = '/home';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    await tester.pumpWidget(MyApp(router: router));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(tab));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  test(
    'Paging запрашивает 20 + 20 + 7, останавливается и обновляется с начала',
    () async {
      final requests = <Uri>[];
      dio.interceptors.insert(
        0,
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options.uri);
            handler.next(options);
          },
        ),
      );
      final adapter = getIt<NewsPagingAdapter>();
      addTearDown(adapter.dispose);
      await adapter.refresh();
      expect(adapter.notifier.values, hasLength(20));
      final first = adapter.notifier.values.first.title;
      await adapter.append();
      expect(adapter.notifier.values, hasLength(40));
      expect(adapter.notifier.values.first.title, first);
      await adapter.append();
      await adapter.append();
      expect(adapter.notifier.values, hasLength(47));
      expect(adapter.notifier.values.map((a) => a.url).toSet(), hasLength(47));
      expect(adapter.notifier.appendPageKey, isNull);
      await adapter.refresh();
      expect(adapter.notifier.values, hasLength(20));
      expect(requests.map((u) => u.queryParameters['page']), [
        '1',
        '2',
        '3',
        '1',
      ]);
      for (final uri in requests) {
        expect(uri.path, '/v2/everything');
        expect(uri.queryParameters['pageSize'], '20');
        expect(uri.queryParameters['q'], 'sport');
        expect(uri.queryParameters['sortBy'], 'popularity');
      }
    },
  );

  test('Параллельные вызовы append не дублируют запрос. После страницы 5 запросов нет', () async {
    final pages = <int>[];
    final release = Completer<void>();
    dio.interceptors.insert(
      0,
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final page = options.queryParameters['page'] as int;
          pages.add(page);
          if (page == 2) await release.future;
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: 200,
              data: {
                'totalResults': 999,
                'articles': List.generate(
                  20,
                  (i) => {'title': 'Article $page.$i'},
                ),
              },
            ),
          );
        },
      ),
    );
    final adapter = getIt<NewsPagingAdapter>();
    addTearDown(adapter.dispose);
    await adapter.refresh();
    final second = adapter.append();
    await adapter.append();
    release.complete();
    await second;
    for (int i = 0; i < 4; i++) {
      await adapter.append();
    }
    expect(pages, [1, 2, 3, 4, 5]);
    expect(adapter.notifier.values, hasLength(100));
    expect(adapter.notifier.appendPageKey, isNull);
  });

  testWidgets(
    'Прокрутка запрашивает вторую страницу. Повтор сохраняет первую',
    (tester) async {
      final requests = <int>[];
      dio.interceptors.insert(
        0,
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final page = options.queryParameters['page'] as int;
            requests.add(page);
            if (page == 2 && requests.where((n) => n == 2).length == 1) {
              handler.reject(DioException(requestOptions: options));
            } else {
              handler.next(options);
            }
          },
        ),
      );
      await openTab(tester, 'Everything');
      expect(find.byType(EveryThingPage), findsOneWidget);
      expect(find.byType(EverythingNewsCard), findsWidgets);
      final list = find
          .descendant(
            of: find.byType(EveryThingPage),
            matching: find.byType(Scrollable),
          )
          .first;
      final scrollable = tester.state<ScrollableState>(list);
      for (
        var i = 0;
        i < 10 && find.text('Повторить').evaluate().isEmpty;
        i++
      ) {
        scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
        await tester.pumpAndSettle();
      }
      expect(find.text('Повторить'), findsOneWidget);
      expect(find.byType(EverythingNewsCard), findsWidgets);
      await tester.ensureVisible(find.text('Повторить'));
      await tester.pumpAndSettle();
      await tap(tester, 'Повторить');
      expect(requests.where((n) => n == 2), hasLength(2));
      expect(find.text('Повторить'), findsNothing);
      scrollable.position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(find.textContaining('Бишкек. Матч'), findsOneWidget);
      final before = requests.length;
      await tester.drag(list, const Offset(0, 420));
      await tester.pumpAndSettle();
      expect(requests.length, before + 1);
      expect(requests.last, 1);
      await tester.tap(find.textContaining('Бишкек. Матч'));
      await tester.pumpAndSettle();
      expect(router.topRoute.name, NewsDetailsRoute.name);
    },
  );

  testWidgets('Пустая выдача и повтор после ошибки первой страницы', (
    tester,
  ) async {
    int calls = 0;
    dio.interceptors.insert(
      0,
      InterceptorsWrapper(
        onRequest: (options, handler) {
          calls++;
          if (calls <= 2) {
            handler.reject(DioException(requestOptions: options));
            return;
          }
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: 200,
              data: {'articles': [], 'totalResults': 0},
            ),
          );
        },
      ),
    );
    await openTab(tester, 'Everything');
    expect(find.text('Не удалось загрузить новости'), findsOneWidget);
    await tap(tester, 'Повторить');
    expect(find.text('Нет данных'), findsOneWidget);
  });

  testWidgets(
    'Preferences. Отмена и закрытие сохраняют сеанс, Да очищает всё и сбрасывает стек',
    (tester) async {
      await openTab(tester, 'Menu');
      final storage = getIt<FlutterSecureStorage>();
      for (final title in [
        'Preferences',
        'ACCOUNT',
        'SETTINGS',
        'GENRES PREFERENCES',
        'LOGOUT',
      ]) {
        expect(find.text(title), findsOneWidget);
      }
      expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(3));
      await tap(tester, 'LOGOUT');
      expect(find.text('Вы уверены?'), findsOneWidget);
      expect(await storage.readAll(), saved);
      await tap(tester, 'Нет');
      expect(router.topRoute.name, MenuRoute.name);
      expect(await storage.readAll(), saved);
      await tap(tester, 'LOGOUT');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(await storage.readAll(), saved);
      await tap(tester, 'LOGOUT');
      await tap(tester, 'Да');
      expect(await storage.readAll(), isEmpty);
      expect(router.stack.map((r) => r.routeData.name), [LoginRoute.name]);
      expect(find.text('Авторизация'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(router.topRoute.name, LoginRoute.name);
      expect(find.text('Preferences'), findsNothing);
      expect(
        await getIt<SharedPreferencesService>().isOnboardingCompleted(),
        isTrue,
      );
    },
  );

  testWidgets('Ошибка хранилища при выходе оставляет пользователя в Menu', (
    tester,
  ) async {
    await getIt.unregister<AuthRepo>();
    getIt.registerLazySingleton<AuthRepo>(_BrokenAuthRepo.new);
    await openTab(tester, 'Menu');
    await tap(tester, 'LOGOUT');
    await tap(tester, 'Да');
    expect(find.text('Не удалось выйти. Попробуйте ещё раз.'), findsOneWidget);
    expect(router.topRoute.name, MenuRoute.name);
  });
}
