import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/storage_keys.dart';

class SecureStorage {
  SecureStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> readAuthToken() => _storage.read(key: StorageKeys.authToken);
  Future<void> writeAuthToken(String token) =>
      _storage.write(key: StorageKeys.authToken, value: token);
  Future<void> clearAuthToken() => _storage.delete(key: StorageKeys.authToken);
}
