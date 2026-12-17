import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../db/app_database.dart';
import '../db/chat_repository.dart';
import '../db/models.dart';
import '../db/notes_repository.dart';
import '../db/processes_repository.dart';
import '../db/reminders_repository.dart';
import '../db/settings_repository.dart';
import '../services/actions_service.dart';
import '../services/ai_service.dart';
import '../services/notification_service.dart';
import '../services/secure_store_service.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../utils/nlp.dart';
import '../widgets/common.dart';

const _suggestions = [
  'Yarın 15:00 dişçi randevusu hatırlat',
  'Not: Market listesi - süt, ekmek, yumurta',
  'Süreç: Vize başvurusu - pasaport fotokopisi, form doldur, randevu al',
  'Bugünümü özetle',
];

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  List<ChatMessage> _messages = [];
  bool _busy = false;
  bool? _hasKey;
  final _ai = AiService();

  ChatRepository get _chatRepo => ChatRepository(AppDatabase.instance);

  @override
  void initState() {
    super.initState();
    // Gönder düğmesi kutu boşken kapalıdır; yazdıkça açılması için
    // metin değiştiğinde bu widget'ın yeniden çizilmesi gerekir.
    _inputCtrl.addListener(_onInputChanged);
    _load();
  }

  void _onInputChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _inputCtrl.removeListener(_onInputChanged);
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rows = await _chatRepo.listMessages();
    final key = await SecureStoreService.instance.getApiKey();
    if (!mounted) return;
    setState(() {
      _messages = rows;
      _hasKey = key != null && key.isNotEmpty;
    });
  }

  Future<AiContext> _buildContext() async {
    final db = AppDatabase.instance;
    final now = DateTime.now();
    final from = startOfDay(now).toIso8601String();
    final to = addDays(startOfDay(now), 1).toIso8601String();
    final userName = await SettingsRepository(db).get(SettingKeys.userName);
    final today = await RemindersRepository(db).listBetween(from, to);
    final overdue = await RemindersRepository(db).listOverdue(from);
    final processes = await ProcessesRepository(db).listProcesses(status: ProcessStatus.active);
    final notes = await NotesRepository(db).listNotes();
    return AiContext(
      userName: userName,
      todayReminders: today.map((r) => '${formatTime(DateTime.parse(r.dueAt))} ${r.title}${r.done ? ' (tamamlandı)' : ''}').toList(),
      overdueReminders: overdue.map((r) => '${formatRelative(r.dueAt)} ${r.title}').toList(),
      activeProcesses: processes.map((p) => '${p.title} (${p.doneSteps}/${p.totalSteps} adım)').toList(),
      recentNotes: notes.take(5).map((n) => n.title).toList(),
    );
  }

  Future<String> _offlineReply(String text) async {
    final intent = parseIntent(text);
    if (intent.type == IntentType.summary) {
      final ctx = await _buildContext();
      final lines = <String>[
        ctx.todayReminders.isNotEmpty
            ? 'Bugün ${ctx.todayReminders.length} hatırlatman var:\n${ctx.todayReminders.map((s) => '• $s').join('\n')}'
            : 'Bugün için hatırlatman yok.',
        if (ctx.overdueReminders.isNotEmpty) 'Gecikmiş: ${ctx.overdueReminders.length}',
        if (ctx.activeProcesses.isNotEmpty) 'Aktif süreçler:\n${ctx.activeProcesses.map((s) => '• $s').join('\n')}',
      ];
      return lines.join('\n\n');
    }
    final actions = intentToActions(intent);
    if (actions.isEmpty) {
      return 'Bunu anlayamadım. "Yarın 15:00 dişçi hatırlat", "Not: ..." ya da "Süreç: Başlık - adım1, adım2" biçimini deneyebilirsin. Daha akıllı yanıtlar için Ayarlar\'dan Claude API anahtarı ekle.';
    }
    final done = await applyAiActions(AppDatabase.instance, actions, scheduleReminder: NotificationService.instance.scheduleReminder);
    return done.join('\n');
  }

  Future<void> _send([String? override]) async {
    final text = (override ?? _inputCtrl.text).trim();
    if (text.isEmpty || _busy) return;
    _inputCtrl.clear();
    setState(() => _busy = true);
    try {
      // Claude'a gönderilecek geçmiş, bu mesaj eklenmeden ÖNCEki son 10 turu kapsar;
      // yeni kullanıcı mesajı ayrıca `message:` alanında gönderilir.
      final priorMessages = _messages.length > 10 ? _messages.sublist(_messages.length - 10) : _messages;
      final history = priorMessages.map((m) => AiTurn(m.role == ChatRole.user ? 'user' : 'assistant', m.content)).toList();

      await _chatRepo.addMessage(ChatRole.user, text);
      _messages = await _chatRepo.listMessages();
      if (mounted) setState(() {});

      String reply;
      final apiKey = await SecureStoreService.instance.getApiKey();
      if (apiKey != null && apiKey.isNotEmpty) {
        try {
          final model = await SettingsRepository(AppDatabase.instance).get(SettingKeys.model) ?? defaultModel;
          final result = await _ai.askAssistant(apiKey: apiKey, model: model, history: history, message: text, context: await _buildContext());
          final done = await applyAiActions(AppDatabase.instance, result.actions, scheduleReminder: NotificationService.instance.scheduleReminder);
          reply = done.isNotEmpty ? '${result.reply}\n\n${done.join('\n')}' : result.reply;
        } catch (e) {
          reply = '⚠️ ${describeAiError(e)}\n\nÇevrimdışı moda geçiyorum:\n${await _offlineReply(text)}';
        }
      } else {
        reply = await _offlineReply(text);
      }

      await _chatRepo.addMessage(ChatRole.assistant, reply);
      final fresh = await _chatRepo.listMessages();
      final voice = await SettingsRepository(AppDatabase.instance).get(SettingKeys.voiceReplies);
      if (!mounted) return;
      setState(() => _messages = fresh);
      if (voice == '1') {
        SpeechService.instance.speak(reply.replaceAll(RegExp(r'[📝⏰🗂️⚠️•]'), ''));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
        }
      });
    }
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sohbeti temizle'),
        content: const Text('Tüm mesajlar silinecek.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Temizle')),
        ],
      ),
    );
    if (ok == true) {
      await _chatRepo.clear();
      setState(() => _messages = []);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => context.push('/ayarlar'),
                    child: AppChip(
                      text: _hasKey == true ? 'Claude bağlı' : 'Çevrimdışı mod · anahtar ekle',
                      tone: _hasKey == true ? 'success' : 'warning',
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.delete_outline), onPressed: _reset),
                ],
              ),
            ),
            Expanded(
              child: _messages.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        const SizedBox(height: AppSpacing.lg),
                        Icon(Icons.auto_awesome, size: 36, color: c.primary),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Merhaba! Not alabilir, hatırlatma kurabilir ve süreçlerini yönetebilirim. Şunları deneyebilirsin:',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: c.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        for (final s in _suggestions) ...[
                          AppButton(title: s, variant: AppButtonVariant.secondary, alignment: MainAxisAlignment.start, onPressed: () => _send(s)),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    )
                  : ListView.builder(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: _messages.length,
                      itemBuilder: (context, i) => _Bubble(m: _messages[i]),
                    ),
            ),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(color: c.card, border: Border(top: BorderSide(color: c.border))),
              child: SafeArea(
                top: false,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        minLines: 1,
                        maxLines: 5,
                        decoration: const InputDecoration(hintText: 'Asistana yaz...'),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    IconButton.filled(
                      onPressed: _busy || _inputCtrl.text.trim().isEmpty ? null : () => _send(),
                      icon: Icon(_busy ? Icons.hourglass_empty : Icons.send),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage m;
  const _Bubble({required this.m});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final mine = m.role == ChatRole.user;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: mine ? c.primary : c.card,
                  border: mine ? null : Border.all(color: c.border),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(AppRadius.lg),
                    topRight: const Radius.circular(AppRadius.lg),
                    bottomLeft: Radius.circular(mine ? AppRadius.lg : 4),
                    bottomRight: Radius.circular(mine ? 4 : AppRadius.lg),
                  ),
                ),
                child: Text(m.content, style: TextStyle(color: mine ? c.onPrimary : c.text)),
              ),
              const SizedBox(height: 2),
              Text(formatTime(DateTime.parse(m.createdAt)), style: TextStyle(color: c.textSecondary, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
