import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class SecureKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class FlutterSecureKeyValueStore implements SecureKeyValueStore {
  final FlutterSecureStorage _storage;

  const FlutterSecureKeyValueStore({
    FlutterSecureStorage? storage,
  }) : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class SecureSessionManager {
  static const String _tokenKey = 'auth_token';
  static const String _nameKey = 'user_name';
  static const String _emailKey = 'user_email';
  static const String _phoneKey = 'user_phone';
  static const String _addressKey = 'user_address';

  final SecureKeyValueStore _secureStore;
  final SharedPreferences _prefs;

  String? _cachedToken;

  final StreamController<void> _unauthorizedController =
      StreamController<void>.broadcast();

  SecureSessionManager(this._secureStore, this._prefs);

  Stream<void> get onUnauthorized => _unauthorizedController.stream;

  Future<void> init() async {
    _cachedToken = await _secureStore.read(_tokenKey);
  }

  String? get token => _cachedToken;

  bool get isLoggedIn => _cachedToken != null && _cachedToken!.isNotEmpty;

  String? get userId {
    final rawToken = _cachedToken;
    if (rawToken == null || rawToken.isEmpty) return null;

    try {
      final parts = rawToken.split('.');
      if (parts.length != 3) return null;

      final normalized = base64Url.normalize(parts[1]);
      final decodedBytes = base64Url.decode(normalized);
      final payload = jsonDecode(utf8.decode(decodedBytes));
      if (payload is! Map) return null;

      final candidate = payload['id'] ?? payload['_id'] ?? payload['sub'];
      if (candidate == null) return null;

      final id = candidate.toString().trim();
      return id.isEmpty ? null : id;
    } catch (_) {
      return null;
    }
  }

  String get userName => _prefs.getString(_nameKey) ?? 'Guest User';
  String get userEmail => _prefs.getString(_emailKey) ?? '';
  String get userPhone => _prefs.getString(_phoneKey) ?? '';
  String get userAddress => _prefs.getString(_addressKey) ?? 'Cairo, Egypt';

  Future<void> saveSession({
    required String token,
    String? name,
    String? email,
    String? phone,
  }) async {
    _cachedToken = token;
    await _secureStore.write(_tokenKey, token);
    if (name != null && name.isNotEmpty) {
      await _prefs.setString(_nameKey, name);
    }
    if (email != null && email.isNotEmpty) {
      await _prefs.setString(_emailKey, email);
    }
    if (phone != null && phone.isNotEmpty) {
      await _prefs.setString(_phoneKey, phone);
    }
  }

  Future<void> updateUserInfo({
    String? name,
    String? email,
    String? phone,
    String? address,
  }) async {
    if (name != null) await _prefs.setString(_nameKey, name);
    if (email != null) await _prefs.setString(_emailKey, email);
    if (phone != null) await _prefs.setString(_phoneKey, phone);
    if (address != null) await _prefs.setString(_addressKey, address);
  }

  Future<void> clearSession() async {
    _cachedToken = null;
    await _secureStore.delete(_tokenKey);
    await _prefs.remove(_nameKey);
    await _prefs.remove(_emailKey);
    await _prefs.remove(_phoneKey);
    await _prefs.remove(_addressKey);
  }

  Future<void> handleUnauthorized() async {
    await clearSession();
    if (!_unauthorizedController.isClosed) {
      _unauthorizedController.add(null);
    }
  }

  Future<void> dispose() async {
    if (!_unauthorizedController.isClosed) {
      await _unauthorizedController.close();
    }
  }
}
