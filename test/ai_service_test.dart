import 'dart:convert';

import 'package:asistanim/services/ai_service.dart';
import 'package:test/test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const ctx = AiContext(
  userName: 'Ahsen',
  todayReminders: ['15:00 Dişçi'],
  overdueReminders: [],
  activeProcesses: [],
  recentNotes: ['Market'],
);

void main() {
  group('parseAiResponse', () {
    test('JSON metin bloğunu çözer', () {
      final r = parseAiResponse({
        'content': [
          {
            'type': 'text',
            'text': '{"reply":"Tamam","actions":[{"type":"create_note","title":"X","content":"","due_at":null,"steps":[]}]}',
          },
        ],
      });
      expect(r.reply, 'Tamam');
      expect(r.actions.first.type, AiActionType.createNote);
    });
    test('refusal durumunda eylem üretmez', () {
      final r = parseAiResponse({'stop_reason': 'refusal', 'content': []});
      expect(r.actions, isEmpty);
    });
    test("bozuk JSON'da ham metni yanıt yapar", () {
      final r = parseAiResponse({
        'content': [
          {'type': 'text', 'text': 'düz metin'},
        ],
      });
      expect(r.reply, 'düz metin');
      expect(r.actions, isEmpty);
    });
  });

  group('buildSystemPrompt', () {
    test('bağlamı ve zamanı içerir', () {
      final p = buildSystemPrompt(ctx, DateTime(2026, 10, 1, 10, 0));
      expect(p, contains('Ahsen'));
      expect(p, contains('15:00 Dişçi'));
      expect(p, contains('2026-10-01T10:00:00'));
    });
  });

  group('askAssistant', () {
    test('doğru başlıklarla POST atar ve yanıtı çözer', () async {
      http.Request? captured;
      final mock = MockClient((req) async {
        captured = req;
        return http.Response(
          jsonEncode({
            'content': [
              {'type': 'text', 'text': '{"reply":"Kuruldu","actions":[]}'},
            ],
            'stop_reason': 'end_turn',
          }),
          200,
        );
      });
      final service = AiService(client: mock);
      final r = await service.askAssistant(apiKey: 'k', model: 'claude-opus-5', history: const [], message: 'selam', context: ctx);
      expect(r.reply, 'Kuruldu');
      expect(captured!.url.toString(), apiUrl);
      expect(captured!.headers['x-api-key'], 'k');
      expect(captured!.headers['anthropic-version'], apiVersion);
      final body = jsonDecode(captured!.body) as Map<String, dynamic>;
      expect(body['model'], 'claude-opus-5');
      expect(body['output_config']['format']['type'], 'json_schema');
      expect((body['messages'] as List).last, {'role': 'user', 'content': 'selam'});
    });

    test('HTTP hatasını AiApiException olarak fırlatır', () async {
      final mock = MockClient((req) async => http.Response(jsonEncode({'error': {'message': 'invalid x-api-key'}}), 401));
      final service = AiService(client: mock);
      expect(
        () => service.askAssistant(apiKey: 'k', model: 'm', history: const [], message: 'x', context: ctx),
        throwsA(isA<AiApiException>()),
      );
    });
  });

  group('describeAiError', () {
    test('durum kodlarını Türkçe mesaja çevirir', () {
      expect(describeAiError(const AiApiException(401, 'x')), contains('anahtarı geçersiz'));
      expect(describeAiError(const AiApiException(429, 'x')), contains('sınırı'));
      expect(describeAiError(const AiApiException(503, 'x')), contains('geçici'));
    });
  });
}
