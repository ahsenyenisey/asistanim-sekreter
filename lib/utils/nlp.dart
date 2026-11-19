/// Çevrimdışı (API anahtarsız) doğal dil ayrıştırıcı.
/// "yarın 15:00 dişçi randevusu hatırlat" gibi Türkçe cümleleri basit kurallarla çözer.
/// Claude API kullanılamadığında yedek olarak devreye girer.
library;

import 'date_utils.dart';

enum IntentType { createReminder, createNote, createProcess, summary, unknown }

class ParsedIntent {
  final IntentType type;
  final String title;
  final String content;
  final DateTime? due;
  final List<String> steps;
  final String text;

  const ParsedIntent._({
    required this.type,
    this.title = '',
    this.content = '',
    this.due,
    this.steps = const [],
    this.text = '',
  });

  factory ParsedIntent.reminder(String title, DateTime due) =>
      ParsedIntent._(type: IntentType.createReminder, title: title, due: due);
  factory ParsedIntent.note(String title, String content) =>
      ParsedIntent._(type: IntentType.createNote, title: title, content: content);
  factory ParsedIntent.process(String title, List<String> steps) =>
      ParsedIntent._(type: IntentType.createProcess, title: title, steps: steps);
  factory ParsedIntent.summary() => const ParsedIntent._(type: IntentType.summary);
  factory ParsedIntent.unknown(String text) => ParsedIntent._(type: IntentType.unknown, text: text);
}

class TimeMatch {
  final int hour;
  final int minute;
  final String match;
  const TimeMatch(this.hour, this.minute, this.match);
}

class DayMatch {
  final DateTime date;
  final String match;
  const DayMatch(this.date, this.match);
}

const Map<String, int> _dayWords = {
  'pazar': 0, 'pazartesi': 1, 'salı': 2, 'sali': 2, 'çarşamba': 3, 'carsamba': 3,
  'perşembe': 4, 'persembe': 4, 'cuma': 5, 'cumartesi': 6,
};

String _lower(String s) => s.toLowerCase();

/// Metin içindeki saat ifadesini bulur ("15:00", "15.30", "saat 9", "sabah 8'de").
TimeMatch? extractTime(String text) {
  final t = _lower(text);

  var m = RegExp(r'\b(\d{1,2})[:.](\d{2})\b').firstMatch(t);
  if (m != null) return TimeMatch(int.parse(m.group(1)!), int.parse(m.group(2)!), m.group(0)!);

  m = RegExp(r"saat\s+(\d{1,2})(?:'?[dt][ea])?\b").firstMatch(t);
  if (m != null) return TimeMatch(int.parse(m.group(1)!), 0, m.group(0)!);

  m = RegExp(r"\b(sabah|öğlen|oglen|akşam|aksam|gece)\s+(\d{1,2})(?:'?[dt][ea])?\b").firstMatch(t);
  if (m != null) {
    var h = int.parse(m.group(2)!);
    final part = m.group(1)!;
    if ((part == 'akşam' || part == 'aksam' || part == 'gece') && h < 12) h += 12;
    if ((part == 'öğlen' || part == 'oglen') && h < 11) h += 12;
    return TimeMatch(h, 0, m.group(0)!);
  }

  m = RegExp(r"\b(\d{1,2})'?[dt][ea]\b").firstMatch(t);
  if (m != null) return TimeMatch(int.parse(m.group(1)!), 0, m.group(0)!);

  return null;
}

/// Metindeki gün ifadesini çözer ("yarın", "bugün", "cuma", "3 gün sonra", "haftaya").
DayMatch? extractDay(String text, DateTime now) {
  final t = _lower(text);
  final today = startOfDay(now);

  var m = RegExp(r'\b(\d{1,2})\s+gün\s+sonra\b').firstMatch(t);
  if (m != null) return DayMatch(addDays(today, int.parse(m.group(1)!)), m.group(0)!);

  m = RegExp(r'\böbür\s*gün\b').firstMatch(t);
  if (m != null) return DayMatch(addDays(today, 2), m.group(0)!);

  m = RegExp(r'\byarın\b').firstMatch(t);
  if (m != null) return DayMatch(addDays(today, 1), m.group(0)!);

  m = RegExp(r'\bbugün\b').firstMatch(t);
  if (m != null) return DayMatch(today, m.group(0)!);

  m = RegExp(r'\bhaftaya\b').firstMatch(t);
  if (m != null) return DayMatch(addDays(today, 7), m.group(0)!);

  for (final entry in _dayWords.entries) {
    final re = RegExp('\\b${entry.key}(?:\\s+günü)?\\b');
    final dm = re.firstMatch(t);
    if (dm != null) {
      var diff = (entry.value - today.weekday % 7 + 7) % 7;
      if (diff == 0) diff = 7;
      return DayMatch(addDays(today, diff), dm.group(0)!);
    }
  }
  return null;
}

String _cleanTitle(String text, List<String> removals) {
  var t = text;
  for (final r in removals) {
    if (r.isEmpty) continue;
    t = t.replaceFirst(RegExp(RegExp.escape(r), caseSensitive: false), ' ');
  }
  t = t
      .replaceAll(
        RegExp(r'\b(hatırlat(ır mısın)?|hatirlat|bana|lütfen|not al|not et|ekle|oluştur|olustur)\b', caseSensitive: false),
        ' ',
      )
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceAll(RegExp(r'^[,:\-\s]+|[,:\-\s]+$'), '');
  if (t.isEmpty) return 'Hatırlatma';
  return t[0].toUpperCase() + t.substring(1);
}

ParsedIntent parseIntent(String text, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final raw = text.trim();
  final t = _lower(raw);
  if (raw.isEmpty) return ParsedIntent.unknown(raw);

  // Not: Dart'ta \b Türkçe karakterlerle güvenilir çalışmayabildiği için
  // özet kalıbında sınır kontrolü yapılmaz.
  if (RegExp(r'(özet|ozet|günüm|gunum|bugün ne var|planım|planim|programım|programim)').hasMatch(t)) {
    return ParsedIntent.summary();
  }

  final noteMatch = RegExp(r'^\s*not(?:\s*al|\s*et)?\s*[:\-]\s*(.+)$', caseSensitive: false).firstMatch(raw);
  if (noteMatch != null) {
    final body = noteMatch.group(1)!.trim();
    final parts = body.split(RegExp(r'\n|\.\s+'));
    final first = parts.first.trim();
    final rest = parts.skip(1).join('. ').trim();
    return ParsedIntent.note(first, rest);
  }

  final processMatch = RegExp(
    r'^\s*(?:süreç|surec|iş|is|görev listesi|gorev listesi)\s*[:\-]\s*([^:]+?)\s*(?:adımlar|adimlar)?\s*[:\-]\s*(.+)$',
    caseSensitive: false,
  ).firstMatch(raw);
  if (processMatch != null) {
    final steps = processMatch
        .group(2)!
        .split(RegExp(r',|;|\n|\d+\)'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return ParsedIntent.process(processMatch.group(1)!.trim(), steps);
  }

  final day = extractDay(raw, n);
  final time = extractTime(raw);
  final wantsReminder = RegExp(r'\b(hatırlat|hatirlat|alarm|randevu|toplantı|toplanti)\b').hasMatch(t) ||
      day != null ||
      time != null;

  if (wantsReminder && (day != null || time != null)) {
    final base = day?.date ?? startOfDay(n);
    var due = DateTime(base.year, base.month, base.day, time?.hour ?? 9, time?.minute ?? 0);
    if (day == null && !due.isAfter(n)) {
      due = due.add(const Duration(days: 1));
    }
    final title = _cleanTitle(raw, [day?.match ?? '', time?.match ?? '']);
    return ParsedIntent.reminder(title, due);
  }

  if (RegExp(r'\b(not|unutma)\b').hasMatch(t)) {
    return ParsedIntent.note(_cleanTitle(raw, []), '');
  }

  return ParsedIntent.unknown(raw);
}
