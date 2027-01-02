import 'package:news_app/core/router/app_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:news_app/core/services/shared_preferences_service.dart';

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/main.dart';

void main() {
  final requests = <Uri>[];
  final delayed = <String, Completer<void>>{};

  setUp(() async {
    requests.clear();
    delayed.clear();
    SharedPreferences.setMockInitialValues({
      SharedPreferencesService.onboardingKey: true,
    });
    FlutterSecureStorage.setMockInitialValues({});
    await setupServiceLocator();
    final dio = getIt<Dio>();
    dio.options.headers['X-Api-Key'] = 'test';
    dio.interceptors.insert(
      0,
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.queryParameters['page'] != null) {
            handler.next(options);
            return;
          }
          requests.add(options.uri);
          final query = options.uri.queryParameters['q']!;
          if (delayed.containsKey(query)) await delayed[query]!.future;
          if (query == 'ошибка') {
            handler.reject(
              DioException(
                requestOptions: options,
                response: Response(requestOptions: options, statusCode: 429),
              ),
            );
            return;
          }
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: 200,
              data: {
                'articles': [
                  if (query != 'пусто') {'title': 'Новости про $query'},
                ],
              },
            ),
          );
        },
      ),
    );
  });
  tearDown(() => getIt.reset());

  Future<void> openNews(WidgetTester tester) async {
    await tester.pumpWidget(MyApp(router: getIt<AppRouter>()));
    await tester.pumpAndSettle();
    if (requests.isNotEmpty) {
      expect(requests.single.queryParameters['q'], 'sport');
    }
    requests.clear();
  }

  Future<void> submit(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField), query);
    await tester.tap(find.byIcon(Icons.search));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('Лупа отправляет q, очистка позволяет сменить тему', (
    tester,
  ) async {
    await openNews(tester);
    await tester.enterText(find.byType(TextField), '  музыка  ');
    expect(requests, isEmpty);
    await tester.tap(find.byTooltip('Найти'));
    await tester.pumpAndSettle();
    expect(requests.single.path, '/v2/everything');
    expect(requests.single.queryParameters, {
      'q': 'музыка',
      'sortBy': 'publishedAt',
    });
    expect(find.text('Новости про музыка'), findsOneWidget);
    await tester.tap(find.byTooltip('Очистить'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    await submit(tester, 'футбол');
    await tester.pumpAndSettle();
    expect(requests.last.queryParameters['q'], 'футбол');
    expect(find.text('Новости про футбол'), findsOneWidget);
    expect(find.text('Новости про музыка'), findsNothing);
  });

  testWidgets('Пробелы, клавиатура, спецсимволы, пустой ответ и ошибка', (
    tester,
  ) async {
    await openNews(tester);
    await submit(tester, '   ');
    expect(requests, isEmpty);
    await tester.enterText(find.byType(TextField), 'C++ & Dart');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(requests.single.queryParameters['q'], 'C++ & Dart');
    await submit(tester, 'пусто');
    await tester.pumpAndSettle();
    expect(find.text('Новостей не найдено'), findsOneWidget);
    await submit(tester, 'ошибка');
    await tester.pumpAndSettle();
    expect(find.textContaining('Лимит запросов'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets(
    'Без ключа приложение объясняет настройку и не отправляет запрос',
    (tester) async {
      getIt<Dio>().options.headers.clear();
      await openNews(tester);
      await submit(tester, 'музыка');
      await tester.pumpAndSettle();
      expect(find.textContaining('NEWS_API_KEY'), findsOneWidget);
      expect(requests, isEmpty);
    },
  );

  testWidgets('Запоздалый ответ не заменяет новую выдачу', (tester) async {
    delayed['музыка'] = Completer<void>();
    await openNews(tester);
    await submit(tester, 'музыка');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await submit(tester, 'футбол');
    await tester.pumpAndSettle();
    expect(find.text('Новости про футбол'), findsOneWidget);
    delayed['музыка']!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Новости про футбол'), findsOneWidget);
  });
}
