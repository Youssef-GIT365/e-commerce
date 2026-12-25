import 'package:ecommerce_app/core/cache/cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('CacheManager', () {
    late SharedPreferences prefs;
    late DateTime now;
    late CacheManager cacheManager;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      now = DateTime.utc(2026, 1, 1, 12, 0, 0);
      cacheManager = CacheManager(prefs, clock: () => now);
    });

    test('writes and reads valid JSON before TTL expiry', () async {
      final data = {
        'title': 'Velora Silk Coat',
        'price': 2450,
        'tags': ['new', 'featured'],
      };

      await cacheManager.writeJson(
        'product_1',
        data,
        ttl: const Duration(hours: 2),
      );

      final result = cacheManager.readJson('product_1');
      expect(result, equals(data));
    });

    test('returns null when TTL is expired unless ignoreExpiry is true',
        () async {
      await cacheManager.writeJson(
        'categories',
        ['Outerwear', 'Footwear'],
        ttl: const Duration(minutes: 30),
      );

      now = now.add(const Duration(minutes: 31));

      expect(cacheManager.readJson('categories'), isNull);
      expect(
        cacheManager.readJson('categories', ignoreExpiry: true),
        equals(['Outerwear', 'Footwear']),
      );
    });

    test('returns null without throwing when stored JSON is corrupted',
        () async {
      await prefs.setString('corrupted_key', '{not valid json');

      expect(() => cacheManager.readJson('corrupted_key'), returnsNormally);
      expect(cacheManager.readJson('corrupted_key'), isNull);
    });

    test('returns null when stored envelope is missing valid expiresAt',
        () async {
      await prefs.setString('bad_envelope', '{"data": {"a": 1}}');

      expect(cacheManager.readJson('bad_envelope'), isNull);
    });

    test('remove deletes cached entry', () async {
      await cacheManager.writeJson('temp_key', {'ok': true});
      expect(cacheManager.readJson('temp_key'), isNotNull);

      await cacheManager.remove('temp_key');
      expect(cacheManager.readJson('temp_key'), isNull);
    });

    test('search history deduplicates entries and enforces max cap of 8',
        () async {
      for (var i = 1; i <= 10; i++) {
        await cacheManager.addSearchQuery('query $i');
      }

      final history = cacheManager.getSearchHistory();
      expect(history.length, equals(CacheManager.maxSearchHistory));
      expect(history.first, equals('query 10'));
      expect(history.last, equals('query 3'));

      // Re-adding an existing query (different case & whitespace) moves it to front without duplicating
      await cacheManager.addSearchQuery('  QUERY 5  ');
      final updated = cacheManager.getSearchHistory();
      expect(updated.length, equals(CacheManager.maxSearchHistory));
      expect(updated.first, equals('QUERY 5'));
      expect(
        updated.where((q) => q.toLowerCase() == 'query 5').length,
        equals(1),
      );
    });

    test('recently viewed deduplicates by id and enforces max cap of 10',
        () async {
      for (var i = 1; i <= 12; i++) {
        await cacheManager.addRecentlyViewed({
          'id': 'p_$i',
          'title': 'Product $i',
        });
      }

      final items = cacheManager.getRecentlyViewed();
      expect(items.length, equals(CacheManager.maxRecentlyViewed));
      expect(items.first['id'], equals('p_12'));
      expect(items.last['id'], equals('p_3'));

      await cacheManager.addRecentlyViewed({
        'id': 'p_5',
        'title': 'Product 5 Updated',
      });
      final updated = cacheManager.getRecentlyViewed();
      expect(updated.length, equals(CacheManager.maxRecentlyViewed));
      expect(updated.first['id'], equals('p_5'));
      expect(updated.where((p) => p['id'] == 'p_5').length, equals(1));
    });
  });
}
