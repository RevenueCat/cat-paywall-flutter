import 'package:cat_articles/core/data/bookmarks_provider.dart';
import 'package:cat_articles/core/data/reading_tracker.dart';
import 'package:cat_articles/core/data/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(CatStorage, SharedPreferences)> storageWith([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  final preferences = await SharedPreferences.getInstance();
  return (CatStorage(preferences), preferences);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('uses the same key names as the sibling samples', () {
    expect(StorageKeys.lastResetDate, 'last_reset_date');
    expect(StorageKeys.readArticlesToday, 'read_articles_today');
    expect(StorageKeys.bookmarkedArticles, 'bookmarked_articles');
  });

  group('reading record', () {
    test('loads an empty record when nothing is stored', () async {
      final (storage, _) = await storageWith();
      expect(storage.loadReadingRecord(), ReadingRecord.empty);
    });

    test('round-trips through SharedPreferences', () async {
      final (storage, preferences) = await storageWith();
      await storage.saveReadingRecord(
        const ReadingRecord(lastResetDate: '2026-11-30', titles: ['a', 'b']),
      );
      expect(preferences.getString('last_reset_date'), '2026-11-30');
      expect(preferences.getStringList('read_articles_today'), ['a', 'b']);
      expect(
        storage.loadReadingRecord(),
        const ReadingRecord(lastResetDate: '2026-11-30', titles: ['a', 'b']),
      );
    });
  });

  group('bookmarks', () {
    test('round-trips through SharedPreferences', () async {
      final (storage, _) = await storageWith();
      await storage.saveBookmarks(['Effective Kotlin']);
      expect(storage.loadBookmarks(), ['Effective Kotlin']);
    });

    test('sets a title on and off', () {
      expect(withBookmark(['a'], 'b', true), ['a', 'b']);
      expect(withBookmark(['a', 'b'], 'a', false), ['b']);
    });

    test('changes nothing when the title already has that state', () {
      expect(withBookmark(['a', 'b'], 'a', true), ['a', 'b']);
      expect(withBookmark(['a'], 'b', false), ['a']);
    });
  });

  group('corrupt data', () {
    test('is dropped instead of crashing at launch', () async {
      final (storage, _) = await storageWith({
        'flutter.bookmarked_articles': 'not a list',
        'flutter.last_reset_date': '2026-11-30',
        'flutter.read_articles_today': 42,
      });
      expect(storage.loadBookmarks(), isEmpty);
      expect(
        storage.loadReadingRecord(),
        const ReadingRecord(lastResetDate: '2026-11-30', titles: []),
      );
    });
  });
}
