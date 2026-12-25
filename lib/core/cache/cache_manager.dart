import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CacheManager {
  static const String recentlyViewedKey = 'cache_recently_viewed';
  static const String searchHistoryKey = 'cache_search_history';
  static const int maxRecentlyViewed = 10;
  static const int maxSearchHistory = 8;

  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  CacheManager(
    this._prefs, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  Future<void> writeJson(
    String key,
    Object data, {
    Duration ttl = const Duration(hours: 6),
  }) async {
    final expiresAt = _clock().add(ttl).millisecondsSinceEpoch;
    final payload = <String, dynamic>{
      'expiresAt': expiresAt,
      'data': data,
    };
    await _prefs.setString(key, jsonEncode(payload));
  }

  dynamic readJson(String key, {bool ignoreExpiry = false}) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;

      final expiresAt = decoded['expiresAt'];
      if (expiresAt is! int) return null;

      if (!ignoreExpiry && _clock().millisecondsSinceEpoch > expiresAt) {
        return null;
      }

      return decoded['data'];
    } catch (_) {
      return null;
    }
  }

  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  List<Map<String, dynamic>> getRecentlyViewed() {
    final raw = _prefs.getString(recentlyViewedKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> addRecentlyViewed(Map<String, dynamic> productJson) async {
    final id = (productJson['id'] ?? productJson['_id'])?.toString();
    final current = List<Map<String, dynamic>>.from(getRecentlyViewed());

    if (id != null && id.isNotEmpty) {
      current.removeWhere(
        (item) => (item['id'] ?? item['_id'])?.toString() == id,
      );
    }

    current.insert(0, Map<String, dynamic>.from(productJson));

    if (current.length > maxRecentlyViewed) {
      current.removeRange(maxRecentlyViewed, current.length);
    }

    await _prefs.setString(recentlyViewedKey, jsonEncode(current));
  }

  Future<void> clearRecentlyViewed() async {
    await _prefs.remove(recentlyViewedKey);
  }

  List<String> getSearchHistory() {
    final raw = _prefs.getString(searchHistoryKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded.whereType<String>().toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> addSearchQuery(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return;

    final current = List<String>.from(getSearchHistory());
    current.removeWhere(
      (existing) => existing.toLowerCase() == normalized.toLowerCase(),
    );
    current.insert(0, normalized);

    if (current.length > maxSearchHistory) {
      current.removeRange(maxSearchHistory, current.length);
    }

    await _prefs.setString(searchHistoryKey, jsonEncode(current));
  }

  Future<void> removeSearchQuery(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return;

    final current = List<String>.from(getSearchHistory());
    current.removeWhere(
      (existing) => existing.toLowerCase() == normalized.toLowerCase(),
    );
    await _prefs.setString(searchHistoryKey, jsonEncode(current));
  }

  Future<void> clearSearchHistory() async {
    await _prefs.remove(searchHistoryKey);
  }
}
