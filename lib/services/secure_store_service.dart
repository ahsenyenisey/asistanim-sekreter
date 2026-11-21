import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _apiKeyKey = 'anthropic_api_key';

/// API anahtarı cihazın güvenli deposunda (Keychain / Keystore) saklanır.
class SecureStoreService {
  SecureStoreService._();
  static final SecureStoreService instance = SecureStoreService._();

  final _storage = const FlutterSecureStorage();

  Future<String?> getApiKey() async {
    return _storage.read(key: _apiKeyKey);
  }

  Future<void> setApiKey(String value) async {
    if (value.isEmpty) {
      await _storage.delete(key: _apiKeyKey);
      return;
    }
    await _storage.write(key: _apiKeyKey, value: value);
  }
}
