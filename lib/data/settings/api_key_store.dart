import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum ApiKeyId { finnhub, coingecko, massive }

/// API keys typed by the user in Ajustes (R-04). They live in the Keychain
/// (iOS) or the Keystore (Android), never in the code or the database.
abstract interface class ApiKeyStore {
  Future<String?> read(ApiKeyId id);

  /// Saves [value], or deletes the key when it is empty.
  Future<void> write(ApiKeyId id, String value);
}

class SecureApiKeyStore implements ApiKeyStore {
  SecureApiKeyStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  String _name(ApiKeyId id) => 'api_key.${id.name}';

  @override
  Future<String?> read(ApiKeyId id) => _storage.read(key: _name(id));

  @override
  Future<void> write(ApiKeyId id, String value) {
    final clean = value.trim();
    return clean.isEmpty
        ? _storage.delete(key: _name(id))
        : _storage.write(key: _name(id), value: clean);
  }
}

/// In-memory store for tests.
class MemoryApiKeyStore implements ApiKeyStore {
  MemoryApiKeyStore([Map<ApiKeyId, String>? keys]) : _keys = {...?keys};
  final Map<ApiKeyId, String> _keys;

  @override
  Future<String?> read(ApiKeyId id) async => _keys[id];

  @override
  Future<void> write(ApiKeyId id, String value) async {
    final clean = value.trim();
    clean.isEmpty ? _keys.remove(id) : _keys[id] = clean;
  }
}
