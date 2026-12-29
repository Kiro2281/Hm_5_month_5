import 'package:injectable/injectable.dart';
import 'package:news_app/core/services/secure_storage/secure_storage_service.dart';

@lazySingleton
class SessionService {
  const SessionService(this._storage);
  final SecureStorageService _storage;
  static const _access = 'access_token';
  static const _refresh = 'refresh_token';

  Future<bool> isAuthorized() async {
    final access = await _storage.read(_access);
    final refresh = await _storage.read(_refresh);
    return access != null &&
        access.trim().isNotEmpty &&
        refresh != null &&
        refresh.trim().isNotEmpty;
  }

  Future<void> save(String access, String refresh) async {
    // Не смешиваем токены разных сеансов при сбое записи.
    await _storage.delete(_access);
    await _storage.write(_refresh, refresh);
    await _storage.write(_access, access);
  }

  Future<void> signOut() => _storage.deleteAll();
}
