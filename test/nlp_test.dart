import 'package:asistanim/utils/nlp.dart';
import 'package:test/test.dart';

// Sabit referans zaman: 1 Ekim 2026 Perşembe, 10:00
final now = DateTime(2026, 10, 1, 10, 0, 0);

void main() {
  group('extractTime', () {
    test('15:30 biçimini çözer', () {
      final r = extractTime('yarın 15:30 toplantı');
      expect(r!.hour, 15);
      expect(r.minute, 30);
    });
    test('"saat 9" biçimini çözer', () {
      final r = extractTime('saat 9 kahvaltı');
      expect(r!.hour, 9);
      expect(r.minute, 0);
    });
    test('"akşam 8" ifadesini 20:00 yapar', () {
      final r = extractTime("akşam 8'de spor");
      expect(r!.hour, 20);
      expect(r.minute, 0);
    });
    test('saat yoksa null döner', () {
      expect(extractTime('market alışverişi'), isNull);
    });
  });

  group('extractDay', () {
    test('"yarın" bir gün sonrasını verir', () {
      final r = extractDay('yarın dişçi', now);
      expect(r!.date.day, 2);
    });
    test('"cuma" bir sonraki cumayı verir', () {
      final r = extractDay('cuma günü rapor teslimi', now);
      expect(r!.date.weekday, DateTime.friday);
      expect(r.date.day, 2);
    });
    test('"3 gün sonra" doğru hesaplanır', () {
      final r = extractDay('3 gün sonra kargo', now);
      expect(r!.date.day, 4);
    });
  });

  group('parseIntent', () {
    test('hatırlatma niyetini tarih ve saatle çözer', () {
      final r = parseIntent('yarın 15:00 dişçi randevusu hatırlat', now: now);
      expect(r.type, IntentType.createReminder);
      expect(r.due!.day, 2);
      expect(r.due!.hour, 15);
      expect(r.title.toLowerCase(), contains('dişçi'));
      expect(r.title.toLowerCase(), isNot(contains('yarın')));
    });
    test('saat geçmişse ertesi güne taşır', () {
      final r = parseIntent('saat 8 ilaç al', now: now);
      expect(r.type, IntentType.createReminder);
      expect(r.due!.day, 2);
    });
    test('"Not:" ile başlayan metni not yapar', () {
      final r = parseIntent('Not: Market listesi - süt, ekmek', now: now);
      expect(r.type, IntentType.createNote);
      expect(r.title, 'Market listesi - süt, ekmek');
    });
    test('"Süreç:" ile süreç ve adımları çözer', () {
      final r = parseIntent('Süreç: Vize başvurusu - pasaport fotokopisi, form doldur, randevu al', now: now);
      expect(r.type, IntentType.createProcess);
      expect(r.title, 'Vize başvurusu');
      expect(r.steps, ['pasaport fotokopisi', 'form doldur', 'randevu al']);
    });
    test('özet isteğini tanır', () {
      expect(parseIntent('bugünümü özetle', now: now).type, IntentType.summary);
    });
    test('anlaşılmayan metinde unknown döner', () {
      expect(parseIntent('merhaba nasılsın', now: now).type, IntentType.unknown);
    });
  });
}
