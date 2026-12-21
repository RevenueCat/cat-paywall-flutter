import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'reading_tracker.dart';

/// Same key names as the Compose, SwiftUI, KMP and React Native samples.
/// shared_preferences stores them with a `flutter.` prefix on the device.
abstract final class StorageKeys {
  static const lastResetDate = 'last_reset_date';
  static const readArticlesToday = 'read_articles_today';
  static const bookmarkedArticles = 'bookmarked_articles';
}

/// The reading quota and the bookmarks, on the device.
class CatStorage {
  const CatStorage(this._preferences);

  final SharedPreferences _preferences;

  ReadingRecord loadReadingRecord() {
    final lastResetDate = _readString(StorageKeys.lastResetDate);
    if (lastResetDate == null) return ReadingRecord.empty;
    return ReadingRecord(
      lastResetDate: lastResetDate,
      titles: _readStringList(StorageKeys.readArticlesToday),
    );
  }

  Future<void> saveReadingRecord(ReadingRecord record) async {
    final lastResetDate = record.lastResetDate;
    if (lastResetDate == null) return;
    await _write(
      StorageKeys.lastResetDate,
      _preferences.setString(StorageKeys.lastResetDate, lastResetDate),
    );
    await _write(
      StorageKeys.readArticlesToday,
      _preferences.setStringList(StorageKeys.readArticlesToday, record.titles),
    );
  }

  List<String> loadBookmarks() =>
      _readStringList(StorageKeys.bookmarkedArticles);

  Future<void> saveBookmarks(List<String> titles) => _write(
    StorageKeys.bookmarkedArticles,
    _preferences.setStringList(StorageKeys.bookmarkedArticles, titles),
  );

  String? _readString(String key) {
    try {
      return _preferences.getString(key);
    } on TypeError catch (error) {
      debugPrint('Ignoring "$key": expected a string ($error)');
      return null;
    }
  }

  // A value of another type under the key is dropped with a warning, so
  // corrupt data cannot crash the app at launch.
  List<String> _readStringList(String key) {
    try {
      return List.unmodifiable(_preferences.getStringList(key) ?? const []);
    } on TypeError catch (error) {
      debugPrint('Ignoring "$key": expected a list of strings ($error)');
      return const [];
    }
  }

  Future<void> _write(String key, Future<bool> write) async {
    if (!await write) throw StateError('Could not save "$key"');
  }
}

/// Overridden in `main()` with the instance loaded before the first frame.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override sharedPreferencesProvider'),
);

final catStorageProvider = Provider<CatStorage>(
  (ref) => CatStorage(ref.watch(sharedPreferencesProvider)),
);
