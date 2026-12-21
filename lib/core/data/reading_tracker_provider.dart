import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'reading_tracker.dart';
import 'storage.dart';

@immutable
final class ReadingTrackerState {
  const ReadingTrackerState({required this.record, required this.today});

  final ReadingRecord record;
  final String today;

  int get todayReadCount => countReadsToday(record, today);
}

/// The device clock. Overridden in tests to cross midnight.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

class ReadingTrackerNotifier extends Notifier<ReadingTrackerState> {
  late Future<ReadingRecord> _pending;

  @override
  ReadingTrackerState build() {
    final record = ref.watch(catStorageProvider).loadReadingRecord();
    final clock = ref.watch(clockProvider);
    // Serializes reads against the persisted record so two quick taps cannot
    // drop a title. The chain never fails, so one failed write cannot reset
    // today's count.
    _pending = Future.value(record);

    // The quota resets lazily by date. Re-read the date when the app comes
    // back to the foreground, or a reader blocked yesterday would stay
    // blocked until a cold start.
    final lifecycle = AppLifecycleListener(
      onResume: () => state = ReadingTrackerState(
        record: state.record,
        today: localDateString(clock()),
      ),
    );
    ref.onDispose(lifecycle.dispose);

    return ReadingTrackerState(record: record, today: localDateString(clock()));
  }

  /// Records a read for today and completes with today's new count.
  Future<int> recordRead(String title) {
    final date = localDateString(ref.read(clockProvider)());
    final storage = ref.read(catStorageProvider);
    final next = _pending.then((current) async {
      final updated = withRead(current, title, date);
      if (identical(updated, current)) return current;
      try {
        await storage.saveReadingRecord(updated);
      } catch (error) {
        // Keep counting in memory: dropping the read would hand out a free
        // article.
        debugPrint('Failed to save the read of "$title": $error');
      }
      return updated;
    });
    _pending = next;
    return next.then((updated) {
      if (ref.mounted) {
        state = ReadingTrackerState(record: updated, today: date);
      }
      return countReadsToday(updated, date);
    });
  }
}

final readingTrackerProvider =
    NotifierProvider<ReadingTrackerNotifier, ReadingTrackerState>(
      ReadingTrackerNotifier.new,
    );
