import 'package:injectable/injectable.dart';
import 'package:news_app/feature/auth/domain/repo/auth_repo.dart';

@LazySingleton()
class LogoutUseCase {
  const LogoutUseCase({required this.repo});

  final AuthRepo repo;

  Future<void> call() => repo.logout();
}
