import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:news_app/core/services/session_service.dart';
import 'package:news_app/feature/auth/data/data_source/remote/api/auth_remote_data_source.dart';

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(@Named('auth') this._dio, this._session);
  final Dio _dio;
  final SessionService _session;

  @override
  Future<bool> auth(String login, String password) async {
    if (const bool.fromEnvironment('DEMO_AUTH')) {
      await _session.save('demo-access', 'demo-refresh');
      return true;
    }
    final response = await _dio.post<Object?>(
      '/auth',
      data: {'login': login, 'password': password},
    );
    if (response.statusCode != 200) return false;
    if (response.data case {
      'accessToken': final String access,
      'refreshToken': final String refresh,
    }) {
      if (access.trim().isEmpty || refresh.trim().isEmpty) return false;
      await _session.save(access, refresh);
      return true;
    }
    return false;
  }
}
