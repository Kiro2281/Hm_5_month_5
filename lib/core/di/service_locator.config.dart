// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:news_app/core/di/service_locator.dart' as _i532;
import 'package:news_app/core/router/app_router.dart' as _i59;
import 'package:news_app/core/services/secure_storage/secure_storage_service.dart'
    as _i164;
import 'package:news_app/core/services/session_service.dart' as _i377;
import 'package:news_app/core/services/shared_preferences_service.dart'
    as _i569;
import 'package:news_app/feature/auth/data/data_source/remote/api/auth_remote_data_source.dart'
    as _i673;
import 'package:news_app/feature/auth/data/data_source/remote/impl/auth_remote_data_source_impl.dart'
    as _i345;
import 'package:news_app/feature/auth/data/repo_impl/auth_repo_impl.dart'
    as _i51;
import 'package:news_app/feature/auth/domain/repo/auth_repo.dart' as _i120;
import 'package:news_app/feature/auth/domain/usecase/login_use_case.dart'
    as _i192;
import 'package:news_app/feature/auth/domain/usecase/logout_use_case.dart'
    as _i278;
import 'package:news_app/feature/auth/ui/bloc/auth_bloc.dart' as _i683;
import 'package:news_app/feature/news/data/data_source/remote/api/news_remote_data_source.dart'
    as _i733;
import 'package:news_app/feature/news/data/data_source/remote/impl/news_remote_data_source_impl.dart'
    as _i453;
import 'package:news_app/feature/news/data/repo_impl/news_repo_impl.dart'
    as _i572;
import 'package:news_app/feature/news/domain/repo/news_repo.dart' as _i971;
import 'package:news_app/feature/news/domain/usecase/get_news_articles_use_case.dart'
    as _i329;
import 'package:news_app/feature/news/ui/adapter/news_paging_adapter.dart'
    as _i764;
import 'package:news_app/feature/news/ui/bloc/news_bloc.dart' as _i40;
import 'package:talker_flutter/talker_flutter.dart' as _i207;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    gh.singleton<_i207.Talker>(() => appModule.talker);
    gh.singleton<_i558.FlutterSecureStorage>(
      () => appModule.flutterSecureStorage,
    );
    gh.singleton<_i361.Dio>(() => appModule.dio());
    gh.lazySingleton<_i59.AppRouter>(() => _i59.AppRouter());
    gh.lazySingleton<_i569.SharedPreferencesService>(
      () => _i569.SharedPreferencesService(),
    );
    gh.lazySingleton<_i361.Dio>(
      () => appModule.authDio(),
      instanceName: 'auth',
    );
    gh.lazySingleton<_i733.NewsRemoteDataSource>(
      () => _i453.NewsRemoteDataSourceImpl(dio: gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i971.NewsRepo>(
      () => _i572.NewsRepoImpl(dataSource: gh<_i733.NewsRemoteDataSource>()),
    );
    gh.lazySingleton<_i329.GetNewsArticlesUseCase>(
      () => _i329.GetNewsArticlesUseCase(repo: gh<_i971.NewsRepo>()),
    );
    gh.lazySingleton<_i164.SecureStorageService>(
      () => _i164.SecureStorageService(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i377.SessionService>(
      () => _i377.SessionService(gh<_i164.SecureStorageService>()),
    );
    gh.factory<_i40.NewsBloc>(
      () => _i40.NewsBloc(
        getNewsArticlesUseCase: gh<_i329.GetNewsArticlesUseCase>(),
      ),
    );
    gh.lazySingleton<_i673.AuthRemoteDataSource>(
      () => _i345.AuthRemoteDataSourceImpl(
        gh<_i361.Dio>(instanceName: 'auth'),
        gh<_i377.SessionService>(),
      ),
    );
    gh.factory<_i764.NewsPagingAdapter>(
      () => _i764.NewsPagingAdapter(newsRepository: gh<_i971.NewsRepo>()),
    );
    gh.lazySingleton<_i120.AuthRepo>(
      () => _i51.AuthRepoImpl(
        dataSource: gh<_i673.AuthRemoteDataSource>(),
        session: gh<_i377.SessionService>(),
      ),
    );
    gh.lazySingleton<_i192.LoginUseCase>(
      () => _i192.LoginUseCase(repo: gh<_i120.AuthRepo>()),
    );
    gh.lazySingleton<_i278.LogoutUseCase>(
      () => _i278.LogoutUseCase(repo: gh<_i120.AuthRepo>()),
    );
    gh.factory<_i683.AuthBloc>(
      () => _i683.AuthBloc(
        loginUseCase: gh<_i192.LoginUseCase>(),
        logoutUseCase: gh<_i278.LogoutUseCase>(),
      ),
    );
    return this;
  }
}

class _$AppModule extends _i532.AppModule {}
