import 'package:asistanim/utils/date_utils.dart';
import 'package:test/test.dart';

final now = DateTime(2026, 10, 1, 10, 0, 0);

void main() {
  test('startOfDay saati sıfırlar', () {
    final d = startOfDay(now);
    expect(d.hour, 0);
    expect(d.day, 1);
  });
  test('addDays ay sınırını aşar', () {
    expect(addDays(DateTime(2026, 10, 31), 1).month, 11);
  });
  test('isSameDay', () {
    expect(isSameDay(now, DateTime(2026, 10, 1, 23, 59)), isTrue);
    expect(isSameDay(now, addDays(now, 1)), isFalse);
  });
  test('formatRelative bugün/yarın etiketler', () {
    expect(formatRelative(DateTime(2026, 10, 1, 14, 30).toIso8601String(), now: now), 'Bugün 14:30');
    expect(formatRelative(DateTime(2026, 10, 2, 9, 5).toIso8601String(), now: now), 'Yarın 09:05');
    expect(formatRelative(DateTime(2026, 11, 12, 18, 0).toIso8601String(), now: now), '12 Kasım 2026 18:00');
  });
  test('isOverdue', () {
    expect(isOverdue(DateTime(2026, 9, 30).toIso8601String(), now: now), isTrue);
    expect(isOverdue(DateTime(2026, 10, 5).toIso8601String(), now: now), isFalse);
  });
  test('toLocalIsoString saat dilimi ekler', () {
    expect(toLocalIsoString(now), matches(RegExp(r'^2026-10-01T10:00:00[+-]\d{2}:\d{2}$')));
  });
}
