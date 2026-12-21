import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'storage.dart';

/// [titles] with [title] set to [bookmarked]. Unchanged when it already is.
List<String> withBookmark(List<String> titles, String title, bool bookmarked) {
  if (titles.contains(title) == bookmarked) return List.unmodifiable(titles);
  return List.unmodifiable(
    bookmarked
        ? [...titles, title]
        : titles.where((bookmark) => bookmark != title),
  );
}

/// The bookmarked article titles, in the order they were added.
class BookmarksNotifier extends Notifier<List<String>> {
  late Future<List<String>> _pending;

  @override
  List<String> build() {
    final titles = ref.watch(catStorageProvider).loadBookmarks();
    // Serializes changes against the persisted list. The chain never fails,
    // so one failed write cannot make the next change start from an empty
    // list.
    _pending = Future.value(titles);
    return titles;
  }

  /// Idempotent, so a repeated call cannot undo the first.
  Future<void> setBookmarked(String title, bool bookmarked) {
    final storage = ref.read(catStorageProvider);
    final next = _pending.then((current) async {
      final updated = withBookmark(current, title, bookmarked);
      try {
        await storage.saveBookmarks(updated);
        return updated;
      } catch (error) {
        debugPrint('Failed to save the bookmark for "$title": $error');
        return current;
      }
    });
    _pending = next;
    return next.then((titles) {
      if (ref.mounted) state = titles;
    });
  }
}

final bookmarksProvider = NotifierProvider<BookmarksNotifier, List<String>>(
  BookmarksNotifier.new,
);
