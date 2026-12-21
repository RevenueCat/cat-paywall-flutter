import 'package:flutter/foundation.dart';

/// Daily reading quota. A read is a unique article title per local day. The
/// reset is lazy: nothing is cleared at midnight, the first read recorded on a
/// new day starts a fresh set.
@immutable
final class ReadingRecord {
  const ReadingRecord({required this.lastResetDate, required this.titles});

  static const empty = ReadingRecord(lastResetDate: null, titles: []);

  /// Local calendar date (`yyyy-MM-dd`) the titles below were read on.
  final String? lastResetDate;
  final List<String> titles;

  @override
  bool operator ==(Object other) =>
      other is ReadingRecord &&
      other.lastResetDate == lastResetDate &&
      listEquals(other.titles, titles);

  @override
  int get hashCode => Object.hash(lastResetDate, Object.hashAll(titles));

  @override
  String toString() => 'ReadingRecord($lastResetDate, $titles)';
}

/// Device-local calendar date as `yyyy-MM-dd`, the same format the sibling
/// samples persist.
String localDateString([DateTime? date]) {
  final local = date ?? DateTime.now();
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '${local.year.toString().padLeft(4, '0')}-$month-$day';
}

int countReadsToday(ReadingRecord record, String today) =>
    record.lastResetDate == today ? record.titles.length : 0;

/// Adds a read of [title] on [today]. Returns [record] itself when [title] was
/// already read that day.
ReadingRecord withRead(ReadingRecord record, String title, String today) {
  if (record.lastResetDate != today) {
    return ReadingRecord(lastResetDate: today, titles: [title]);
  }
  if (record.titles.contains(title)) return record;
  return ReadingRecord(lastResetDate: today, titles: [...record.titles, title]);
}
