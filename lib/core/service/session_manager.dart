import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String _tokenKey = 'auth_token';
  static const String _nameKey = 'user_name';
  static const String _emailKey = 'user_email';
  static const String _phoneKey = 'user_phone';
  static const String _addressKey = 'user_address';

  final SharedPreferences _prefs;

  SessionManager(this._prefs);

  String? get token => _prefs.getString(_tokenKey);
  String get userName => _prefs.getString(_nameKey) ?? 'Guest User';
  String get userEmail => _prefs.getString(_emailKey) ?? '';
  String get userPhone => _prefs.getString(_phoneKey) ?? '';
  String get userAddress =>
      _prefs.getString(_addressKey) ?? 'Cairo, Egypt';

  bool get isLoggedIn => token != null && token!.isNotEmpty;

  Future<void> saveSession({
    required String token,
    String? name,
    String? email,
    String? phone,
  }) async {
    await _prefs.setString(_tokenKey, token);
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
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_nameKey);
    await _prefs.remove(_emailKey);
    await _prefs.remove(_phoneKey);
    await _prefs.remove(_addressKey);
  }
}
