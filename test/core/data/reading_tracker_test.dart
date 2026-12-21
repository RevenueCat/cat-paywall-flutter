import 'package:cat_articles/core/data/reading_tracker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('localDateString', () {
    test('formats the local calendar date as yyyy-MM-dd with zero padding', () {
      expect(localDateString(DateTime(2026, 1, 5, 23, 59)), '2026-01-05');
    });
  });

  group('countReadsToday', () {
    test('is 0 when nothing was ever read', () {
      expect(countReadsToday(ReadingRecord.empty, '2026-11-30'), 0);
    });

    test('is 0 when the stored reads are from another day (lazy reset)', () {
      const record = ReadingRecord(
        lastResetDate: '2026-11-29',
        titles: ['a', 'b'],
      );
      expect(countReadsToday(record, '2026-11-30'), 0);
    });

    test('counts the titles read today', () {
      const record = ReadingRecord(
        lastResetDate: '2026-11-30',
        titles: ['a', 'b'],
      );
      expect(countReadsToday(record, '2026-11-30'), 2);
    });
  });

  group('withRead', () {
    test('starts a fresh set on a new day', () {
      const record = ReadingRecord(
        lastResetDate: '2026-11-29',
        titles: ['a', 'b', 'c'],
      );
      expect(
        withRead(record, 'd', '2026-11-30'),
        const ReadingRecord(lastResetDate: '2026-11-30', titles: ['d']),
      );
    });

    test('adds a new title on the same day', () {
      const record = ReadingRecord(lastResetDate: '2026-11-30', titles: ['a']);
      expect(withRead(record, 'b', '2026-11-30').titles, ['a', 'b']);
    });

    test('counts re-opening the same article once (set semantics)', () {
      const record = ReadingRecord(lastResetDate: '2026-11-30', titles: ['a']);
      final updated = withRead(record, 'a', '2026-11-30');
      expect(identical(updated, record), isTrue);
      expect(countReadsToday(updated, '2026-11-30'), 1);
    });
  });
}
