import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/core/router/app_router.dart';
import 'package:news_app/core/router/app_router.gr.dart';
import 'package:news_app/core/services/session_service.dart';
import 'package:news_app/core/services/shared_preferences_service.dart';
import 'package:news_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const key = SharedPreferencesService.onboardingKey;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await setupServiceLocator();
    addTearDown(getIt.reset);
  });

  Future<void> launch(WidgetTester tester) async {
    getIt<Dio>().options.headers.clear();
    await tester.pumpWidget(MyApp(router: getIt<AppRouter>()));
    await tester.pumpAndSettle();
  }

  Future<void> restart(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await getIt.reset();
    await setupServiceLocator();
    await (await SharedPreferences.getInstance()).reload();
    await launch(tester);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Три страницы, затем только вход. Повторно гостю открывается лента',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 720);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await launch(tester);
      expect(find.text('Новости в одной ленте'), findsOneWidget);
      await tap(tester, 'Далее');
      expect(find.text('Поиск по теме'), findsOneWidget);
      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(find.text('Подробности статьи'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(key), isNull);
      await tap(tester, 'Перейти ко входу');
      expect(prefs.getBool(key), isTrue);
      expect(getIt<AppRouter>().topRoute.name, LoginRoute.name);
      expect(getIt<AppRouter>().stack, hasLength(1));
      await restart(tester);
      expect(getIt<AppRouter>().topRoute.name, NewsRoute.name);
      expect(find.byType(PageView), findsNothing);
    },
  );

  testWidgets('Прерывание на второй странице не завершает онбординг', (
    tester,
  ) async {
    await launch(tester);
    await tap(tester, 'Далее');
    await restart(tester);
    expect(find.text('Новости в одной ленте'), findsOneWidget);
  });

  testWidgets(
    'Успешный вход сохраняет токены. При новом запуске вошедшему снова показывается вход',
    (tester) async {
      SharedPreferences.setMockInitialValues({key: true});
      await launch(tester);
      expect(getIt<AppRouter>().topRoute.name, NewsRoute.name);
      await tester.tap(find.bySemanticsLabel('Menu'));
      await tester.pumpAndSettle();
      await tap(tester, 'ACCOUNT');
      expect(getIt<AppRouter>().topRoute.name, LoginRoute.name);

      final requests = <RequestOptions>[];
      getIt<Dio>(instanceName: 'auth').interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            requests.add(request);
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: {
                  'accessToken': 'access',
                  if (requests.length > 1) 'refreshToken': 'refresh',
                },
              ),
            );
          },
        ),
      );
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, '  reader  ');
      await tester.enterText(fields.last, 'example');
      await tap(tester, 'Авторизоваться');
      expect(find.text('Авторизация не пройдена'), findsOneWidget);
      expect(await getIt<SessionService>().isAuthorized(), isFalse);
      expect(requests.single.path, '/auth');
      expect(requests.single.method, 'POST');
      expect(requests.single.data, {'login': 'reader', 'password': 'example'});
      expect(requests.single.headers.containsKey('X-Api-Key'), isFalse);
      await tap(tester, 'Авторизоваться');
      expect(getIt<AppRouter>().topRoute.name, NewsRoute.name);
      expect(await getIt<SessionService>().isAuthorized(), isTrue);
      await restart(tester);
      expect(getIt<AppRouter>().topRoute.name, LoginRoute.name);
      expect(find.text('Авторизация'), findsOneWidget);
      expect(find.text('example'), findsNothing);
    },
  );

  testWidgets('Неполный сеанс считается гостевым', (tester) async {
    SharedPreferences.setMockInitialValues({key: true});
    FlutterSecureStorage.setMockInitialValues({'access_token': 'access'});
    await launch(tester);
    expect(getIt<AppRouter>().topRoute.name, NewsRoute.name);
  });

  test('Выход удаляет оба токена и сохраняет отметку об онбординге', () async {
    final settings = getIt<SharedPreferencesService>();
    final session = getIt<SessionService>();
    await settings.completeOnboarding();
    await session.save('access', 'refresh');
    await getIt<FlutterSecureStorage>().write(key: 'extra', value: 'data');
    await session.signOut();
    expect(await session.isAuthorized(), isFalse);
    expect(await getIt<FlutterSecureStorage>().readAll(), isEmpty);
    expect(await settings.isOnboardingCompleted(), isTrue);
  });
}
