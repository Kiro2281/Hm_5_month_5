import 'package:news_app/core/services/demo_news.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';

import 'service_locator.config.dart';

final getIt = GetIt.instance;

@InjectableInit()
Future<void> setupServiceLocator() async => getIt.init();

@module
abstract class AppModule {
  @singleton
  Talker get talker => TalkerFlutter.init();

  @singleton
  FlutterSecureStorage get flutterSecureStorage => const FlutterSecureStorage();

  // У учебной авторизации отдельный клиент без ключа NewsAPI и логирования пароля.
  @Named('auth')
  @lazySingleton
  Dio authDio() => Dio(
    BaseOptions(
      baseUrl: 'https://geeks.free.beeceptor.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      followRedirects: false,
    ),
  );

  @singleton
  Dio dio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: "https://newsapi.org/",
        headers: {'X-Api-Key': const String.fromEnvironment('NEWS_API_KEY')},
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
    dio.interceptors.add(DemoNews());
    dio.interceptors.add(
      TalkerDioLogger(
        talker: getIt<Talker>(),
        settings: const TalkerDioLoggerSettings(
          printRequestData: true,
          printRequestHeaders: false,
          printErrorHeaders: false,
          hiddenHeaders: {'X-Api-Key'},
          printResponseData: true,
          printResponseMessage: true,
          printResponseHeaders: true,
          printResponseTime: true,
        ),
      ),
    );
    return dio;
  }
}
