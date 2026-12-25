import 'dart:convert';

import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InMemorySecureKeyValueStore implements SecureKeyValueStore {
  final Map<String, String> storage = {};

  @override
  Future<void> delete(String key) async {
    storage.remove(key);
  }

  @override
  Future<String?> read(String key) async {
    return storage[key];
  }

  @override
  Future<void> write(String key, String value) async {
    storage[key] = value;
  }
}

String _buildJwt(Map<String, dynamic> payload) {
  final header = base64Url.encode(utf8.encode(jsonEncode({
    'alg': 'HS256',
    'typ': 'JWT',
  })));
  final body = base64Url.encode(utf8.encode(jsonEncode(payload)));
  return '$header.$body.signature';
}

void main() {
  group('SecureSessionManager', () {
    late InMemorySecureKeyValueStore secureStore;
    late SharedPreferences prefs;
    late SecureSessionManager sessionManager;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      secureStore = InMemorySecureKeyValueStore();
      sessionManager = SecureSessionManager(secureStore, prefs);
    });

    tearDown(() async {
      await sessionManager.dispose();
    });

    test('saveSession writes token to secure store and not SharedPreferences',
        () async {
      final jwt = _buildJwt({'id': 'user_123', 'name': 'Layla'});

      await sessionManager.saveSession(
        token: jwt,
        name: 'Layla',
        email: 'layla@example.com',
        phone: '01000000000',
      );

      expect(sessionManager.token, equals(jwt));
      expect(sessionManager.isLoggedIn, isTrue);
      expect(secureStore.storage['auth_token'], equals(jwt));
      expect(prefs.getString('auth_token'), isNull);
      expect(sessionManager.userName, equals('Layla'));
      expect(sessionManager.userEmail, equals('layla@example.com'));
      expect(sessionManager.userPhone, equals('01000000000'));
    });

    test('init loads cached token from secure store into memory', () async {
      final jwt = _buildJwt({'id': 'user_456'});
      await secureStore.write('auth_token', jwt);

      expect(sessionManager.isLoggedIn, isFalse);

      await sessionManager.init();

      expect(sessionManager.token, equals(jwt));
      expect(sessionManager.isLoggedIn, isTrue);
      expect(sessionManager.userId, equals('user_456'));
    });

    test('userId extracts id from valid JWT and returns null on malformed JWT',
        () async {
      final validJwt = _buildJwt({'id': '65f0a1b2c3d4e5f6'});
      await sessionManager.saveSession(token: validJwt);
      expect(sessionManager.userId, equals('65f0a1b2c3d4e5f6'));

      final underscoreIdJwt = _buildJwt({'_id': 'alt_id_99'});
      await sessionManager.saveSession(token: underscoreIdJwt);
      expect(sessionManager.userId, equals('alt_id_99'));

      final subJwt = _buildJwt({'sub': 'sub_id_42'});
      await sessionManager.saveSession(token: subJwt);
      expect(sessionManager.userId, equals('sub_id_42'));

      await sessionManager.saveSession(token: 'not-a-valid-jwt');
      expect(sessionManager.userId, isNull);

      await sessionManager.saveSession(token: 'a.!!!invalid_base64!!!.c');
      expect(sessionManager.userId, isNull);
    });

    test('clearSession wipes token from secure store, memory, and prefs',
        () async {
      final jwt = _buildJwt({'id': 'user_789'});
      await sessionManager.saveSession(
        token: jwt,
        name: 'Omar',
        email: 'omar@example.com',
        phone: '01111111111',
      );
      await sessionManager.updateUserInfo(address: 'Maadi, Cairo');

      await sessionManager.clearSession();

      expect(sessionManager.token, isNull);
      expect(sessionManager.isLoggedIn, isFalse);
      expect(sessionManager.userId, isNull);
      expect(secureStore.storage.containsKey('auth_token'), isFalse);
      expect(prefs.getString('user_name'), isNull);
      expect(prefs.getString('user_email'), isNull);
      expect(prefs.getString('user_phone'), isNull);
      expect(prefs.getString('user_address'), isNull);
    });

    test('handleUnauthorized clears session and emits on onUnauthorized',
        () async {
      final jwt = _buildJwt({'id': 'user_unauth'});
      await sessionManager.saveSession(token: jwt, name: 'Nour');

      var unauthorizedEvents = 0;
      final sub = sessionManager.onUnauthorized.listen((_) {
        unauthorizedEvents++;
      });

      await sessionManager.handleUnauthorized();
      await Future<void>.delayed(Duration.zero);

      expect(sessionManager.isLoggedIn, isFalse);
      expect(sessionManager.token, isNull);
      expect(secureStore.storage.containsKey('auth_token'), isFalse);
      expect(unauthorizedEvents, equals(1));

      await sub.cancel();
    });
  });
}
