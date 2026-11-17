/// Tarih yardımcıları. Tüm değerler cihazın yerel saat dilimine göre biçimlendirilir.
library;

const _dayNames = ['Pazar', 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi'];
const _monthNames = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

String _pad(int n) => n.toString().padLeft(2, '0');

DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime addDays(DateTime d, int days) => d.add(Duration(days: days));

bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

String formatTime(DateTime d) => '${_pad(d.hour)}:${_pad(d.minute)}';

String formatDate(DateTime d) => '${d.day} ${_monthNames[d.month - 1]} ${d.year}';

String formatDayName(DateTime d) => _dayNames[d.weekday % 7];

/// "Bugün 14:30", "Yarın 09:00", "12 Ekim 2026 18:00" gibi kısa biçim.
String formatRelative(String iso, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  final time = formatTime(d);
  if (isSameDay(d, n)) return 'Bugün $time';
  if (isSameDay(d, addDays(n, 1))) return 'Yarın $time';
  if (isSameDay(d, addDays(n, -1))) return 'Dün $time';
  return '${formatDate(d)} $time';
}

String formatDateTime(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  return '${formatDate(d)} ${formatTime(d)}';
}

bool isOverdue(String iso, {DateTime? now}) {
  final d = DateTime.tryParse(iso);
  if (d == null) return false;
  return d.isBefore(now ?? DateTime.now());
}

/// Yerel saat dilimi offset'ini içeren ISO benzeri string ("2026-10-01T14:30:00+03:00").
String toLocalIsoString(DateTime d) {
  final offset = d.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final abs = offset.abs();
  final hh = _pad(abs.inHours);
  final mm = _pad(abs.inMinutes.remainder(60));
  return '${d.year}-${_pad(d.month)}-${_pad(d.day)}'
      'T${_pad(d.hour)}:${_pad(d.minute)}:${_pad(d.second)}'
      '$sign$hh:$mm';
}
