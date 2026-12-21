import 'package:cat_articles/core/data/bookmarks_provider.dart';
import 'package:cat_articles/core/data/reading_tracker.dart';
import 'package:cat_articles/core/data/reading_tracker_provider.dart';
import 'package:cat_articles/core/data/storage.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fails the next write it is told to, like a full disk.
class FlakyStorage extends CatStorage {
  FlakyStorage(super.preferences);

  bool failNextWrite = false;

  void _maybeFail() {
    if (failNextWrite) {
      failNextWrite = false;
      throw StateError('disk full');
    }
  }

  @override
  Future<void> saveBookmarks(List<String> titles) async {
    _maybeFail();
    await super.saveBookmarks(titles);
  }

  @override
  Future<void> saveReadingRecord(ReadingRecord record) async {
    _maybeFail();
    await super.saveReadingRecord(record);
  }
}

Future<(ProviderContainer, FlakyStorage, SharedPreferences)>
createContainer() async {
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  final storage = FlakyStorage(preferences);
  final container = ProviderContainer(
    overrides: [catStorageProvider.overrideWithValue(storage)],
  );
  addTearDown(container.dispose);
  return (container, storage, preferences);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('keeps existing bookmarks when one save fails', () async {
    final (container, storage, preferences) = await createContainer();
    final bookmarks = container.read(bookmarksProvider.notifier);

    await bookmarks.setBookmarked('A', true);
    await bookmarks.setBookmarked('B', true);
    storage.failNextWrite = true;
    await bookmarks.setBookmarked('C', true);
    expect(container.read(bookmarksProvider), ['A', 'B']);

    await bookmarks.setBookmarked('D', true);
    expect(preferences.getStringList('bookmarked_articles'), ['A', 'B', 'D']);
  });

  test('keeps counting reads when one save fails', () async {
    final (container, storage, preferences) = await createContainer();
    final reading = container.read(readingTrackerProvider.notifier);

    await reading.recordRead('A');
    await reading.recordRead('B');
    storage.failNextWrite = true;
    await reading.recordRead('C');

    final count = await reading.recordRead('D');
    expect(count, 4);
    expect(container.read(readingTrackerProvider).todayReadCount, 4);
    expect(preferences.getStringList('read_articles_today'), [
      'A',
      'B',
      'C',
      'D',
    ]);
  });

  test('starts a new day when the app resumes after midnight', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    var now = DateTime(2026, 12, 21, 23, 50);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    final reading = container.read(readingTrackerProvider.notifier);
    for (final title in ['A', 'B', 'C', 'D']) {
      await reading.recordRead(title);
    }
    expect(container.read(readingTrackerProvider).todayReadCount, 4);

    // The reader leaves the app blocked and comes back the next morning.
    final binding = TestWidgetsFlutterBinding.instance
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    now = DateTime(2026, 12, 22, 8);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    expect(container.read(readingTrackerProvider).todayReadCount, 0);
    expect(await reading.recordRead('E'), 1);
  });

  test('loads what an earlier launch saved', () async {
    SharedPreferences.setMockInitialValues({
      'flutter.last_reset_date': localDateString(),
      'flutter.read_articles_today': ['A', 'B'],
      'flutter.bookmarked_articles': ['A'],
    });
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);

    expect(container.read(readingTrackerProvider).todayReadCount, 2);
    expect(container.read(bookmarksProvider), ['A']);
  });
}
