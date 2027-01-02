import 'package:injectable/injectable.dart';
import 'package:news_app/core/services/session_service.dart';
import 'package:news_app/feature/auth/data/data_source/remote/api/auth_remote_data_source.dart';
import 'package:news_app/feature/auth/domain/repo/auth_repo.dart';

@LazySingleton(as: AuthRepo)
class AuthRepoImpl implements AuthRepo {
  const AuthRepoImpl({required this.dataSource, required this.session});

  final AuthRemoteDataSource dataSource;
  final SessionService session;

  @override
  Future<bool> auth(String login, String password) async {
    return dataSource.auth(login, password);
  }

  // Полностью очищает FlutterSecureStorage.
  @override
  Future<void> logout() => session.signOut();
}
