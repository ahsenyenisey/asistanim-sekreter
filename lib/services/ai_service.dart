import 'dart:convert';
import 'package:http/http.dart' as http;

import '../utils/date_utils.dart';

/// Claude Messages API istemcisi (doğrudan HTTPS).
///
/// Kullanıcının mesajı yapılandırılmış JSON olarak (yanıt + uygulamanın
/// çalıştıracağı eylemler) döner.
///
/// Not: Bu bir öğrenci/kişisel projedir; API anahtarı cihazda güvenli depoda
/// tutulur ve doğrudan istemciden çağrı yapılır. Üretim ortamında anahtarın
/// bir arka uç sunucusunda tutulması önerilir.

const apiUrl = 'https://api.anthropic.com/v1/messages';
const apiVersion = '2023-06-01';
// Güvenlik sınıflandırıcısı bir isteği reddederse sunucu tarafında yedek modele yönlendirir.
const betaFallback = 'server-side-fallback-2026-07-01';

const defaultModel = 'claude-opus-5';

const modelOptions = [
  (id: 'claude-opus-5', label: 'Claude Opus 5 (varsayılan)'),
  (id: 'claude-sonnet-5', label: 'Claude Sonnet 5 (hızlı)'),
  (id: 'claude-haiku-4-5', label: 'Claude Haiku 4.5 (ekonomik)'),
];

enum AiActionType { createNote, createReminder, createProcess }

AiActionType? _actionTypeFromString(String s) {
  switch (s) {
    case 'create_note':
      return AiActionType.createNote;
    case 'create_reminder':
      return AiActionType.createReminder;
    case 'create_process':
      return AiActionType.createProcess;
    default:
      return null;
  }
}

class AiAction {
  final AiActionType type;
  final String title;
  final String content;
  final String? dueAt;
  final List<String> steps;

  const AiAction({
    required this.type,
    required this.title,
    required this.content,
    required this.dueAt,
    required this.steps,
  });

  factory AiAction.fromJson(Map<String, dynamic> j) {
    final type = _actionTypeFromString(j['type'] as String? ?? '') ?? AiActionType.createNote;
    return AiAction(
      type: type,
      title: j['title'] as String? ?? '',
      content: j['content'] as String? ?? '',
      dueAt: j['due_at'] as String?,
      steps: (j['steps'] as List?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }
}

class AiResult {
  final String reply;
  final List<AiAction> actions;
  const AiResult({required this.reply, required this.actions});
}

class AiContext {
  final String? userName;
  final List<String> todayReminders;
  final List<String> overdueReminders;
  final List<String> activeProcesses;
  final List<String> recentNotes;

  const AiContext({
    this.userName,
    this.todayReminders = const [],
    this.overdueReminders = const [],
    this.activeProcesses = const [],
    this.recentNotes = const [],
  });
}

class AiTurn {
  final String role; // 'user' | 'assistant'
  final String content;
  const AiTurn(this.role, this.content);
}

/// API'den dönen hata; durum koduna göre Türkçe mesaj üretmek için kullanılır.
class AiApiException implements Exception {
  final int status;
  final String message;
  const AiApiException(this.status, this.message);
  @override
  String toString() => 'AiApiException($status): $message';
}

const Map<String, dynamic> outputSchema = {
  'type': 'object',
  'additionalProperties': false,
  'required': ['reply', 'actions'],
  'properties': {
    'reply': {
      'type': 'string',
      'description': 'Kullanıcıya gösterilecek kısa, samimi Türkçe yanıt.',
    },
    'actions': {
      'type': 'array',
      'description': 'Uygulamanın çalıştıracağı eylemler. Eylem gerekmiyorsa boş dizi.',
      'items': {
        'type': 'object',
        'additionalProperties': false,
        'required': ['type', 'title', 'content', 'due_at', 'steps'],
        'properties': {
          'type': {
            'type': 'string',
            'enum': ['create_note', 'create_reminder', 'create_process'],
          },
          'title': {'type': 'string'},
          'content': {'type': 'string', 'description': 'Not içeriği, hatırlatma açıklaması veya süreç açıklaması.'},
          'due_at': {
            'anyOf': [
              {'type': 'string'},
              {'type': 'null'},
            ],
            'description': 'Sadece create_reminder için: yerel saat dilimli ISO-8601 (örn. 2026-10-02T15:00:00+03:00).',
          },
          'steps': {
            'type': 'array',
            'items': {'type': 'string'},
            'description': 'Sadece create_process için adımlar.',
          },
        },
      },
    },
  },
};

String buildSystemPrompt(AiContext ctx, DateTime now) {
  final name = ctx.userName != null && ctx.userName!.isNotEmpty ? ' Kullanıcının adı ${ctx.userName}.' : '';
  String list(List<String> arr) => arr.isEmpty ? '- (yok)' : arr.map((s) => '- $s').join('\n');
  return [
    'Sen "Asistanım" adlı kişisel sekreter uygulamasının yapay zekâ asistanısın.$name',
    'Görevin: kullanıcının günlük işleriyle ilgili not almak, hatırlatma kurmak, çok adımlı süreçler (iş akışları) oluşturmak ve gününü özetlemek.',
    'Her zaman Türkçe, kısa ve doğal yanıt ver. Gereksiz uzun açıklama yapma.',
    'Kullanıcı bir hatırlatma istiyorsa create_reminder eylemi üret ve due_at alanını, verilen şu anki zamana göre hesaplayıp yerel saat dilimli ISO-8601 biçiminde doldur.',
    'Saat verilmemişse 09:00 varsay. Geçmiş bir zaman çıkıyorsa bir sonraki uygun güne taşı.',
    'Kullanıcı bir şey not etmek istiyorsa create_note; birden fazla adımı olan bir iş tanımlıyorsa create_process (adımları steps dizisine yaz) üret.',
    'Sohbet, soru ya da özet isteği için eylem üretme; sadece reply doldur.',
    'Özet istenirse aşağıdaki bağlamı kullanarak günün planını anlat.',
    '',
    'Şu anki zaman: ${toLocalIsoString(now)}',
    '',
    'Bugünün hatırlatmaları:',
    list(ctx.todayReminders),
    'Gecikmiş hatırlatmalar:',
    list(ctx.overdueReminders),
    'Aktif süreçler:',
    list(ctx.activeProcesses),
    'Son notlar:',
    list(ctx.recentNotes),
  ].join('\n');
}

/// Yanıt gövdesindeki metin bloklarını birleştirip JSON'a çevirir.
AiResult parseAiResponse(Map<String, dynamic> body) {
  if (body['stop_reason'] == 'refusal') {
    return const AiResult(reply: 'Bu isteğe yanıt veremiyorum. Başka nasıl yardımcı olabilirim?', actions: []);
  }
  final content = (body['content'] as List?) ?? const [];
  final text = content
      .where((b) => b is Map && b['type'] == 'text' && b['text'] is String)
      .map((b) => (b as Map)['text'] as String)
      .join();
  try {
    final parsed = jsonDecode(text) as Map<String, dynamic>;
    final reply = parsed['reply'] is String ? parsed['reply'] as String : 'Tamam.';
    final actions = (parsed['actions'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(AiAction.fromJson)
            .toList() ??
        const <AiAction>[];
    return AiResult(reply: reply, actions: actions);
  } catch (_) {
    return AiResult(reply: text.isNotEmpty ? text : 'Yanıt alınamadı.', actions: const []);
  }
}

class AiService {
  final http.Client _client;
  AiService({http.Client? client}) : _client = client ?? http.Client();

  Future<AiResult> askAssistant({
    required String apiKey,
    required String model,
    required List<AiTurn> history,
    required String message,
    required AiContext context,
  }) async {
    final messages = [
      ...history.map((t) => {'role': t.role, 'content': t.content}),
      {'role': 'user', 'content': message},
    ];

    final res = await _client.post(
      Uri.parse(apiUrl),
      headers: {
        'content-type': 'application/json',
        'x-api-key': apiKey,
        'anthropic-version': apiVersion,
        'anthropic-beta': betaFallback,
      },
      body: jsonEncode({
        'model': model,
        'max_tokens': 4096,
        'fallbacks': 'default',
        'system': buildSystemPrompt(context, DateTime.now()),
        'messages': messages,
        'output_config': {
          'effort': 'low',
          'format': {'type': 'json_schema', 'schema': outputSchema},
        },
      }),
    );

    Map<String, dynamic> body;
    try {
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      body = const {};
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      final err = body['error'];
      final msg = err is Map ? (err['message'] as String? ?? 'HTTP ${res.statusCode}') : 'HTTP ${res.statusCode}';
      throw AiApiException(res.statusCode, msg);
    }
    return parseAiResponse(body);
  }
}

/// Hata nesnesini kullanıcıya gösterilebilir Türkçe mesaja çevirir.
String describeAiError(Object error) {
  if (error is AiApiException) {
    if (error.status == 401) return 'API anahtarı geçersiz. Ayarlar sayfasından kontrol edin.';
    if (error.status == 429) return 'İstek sınırı aşıldı. Biraz sonra tekrar deneyin.';
    if (error.status == 400) return 'İstek reddedildi: ${error.message}';
    if (error.status >= 500) return 'Claude sunucusu geçici olarak yanıt vermiyor. Tekrar deneyin.';
    return 'API hatası (${error.status}): ${error.message}';
  }
  return 'Sunucuya bağlanılamadı. İnternet bağlantınızı kontrol edin.';
}
