import 'package:sqflite_common_ffi/sqflite_ffi.dart' show Database;

import '../db/notes_repository.dart';
import '../db/processes_repository.dart';
import '../db/reminders_repository.dart';
import '../utils/date_utils.dart';
import '../utils/nlp.dart';
import 'ai_service.dart';

/// Bir hatırlatmayı zamanlayıp bildirim kimliğini döndüren fonksiyon imzası.
/// Gerçek uygulamada `NotificationService.instance.scheduleReminder` verilir;
/// bu sayede bu dosya `flutter_local_notifications` paketine (ve dolayısıyla
/// Flutter motoruna) bağımlı olmadan `dart test` ile test edilebilir.
typedef ReminderScheduler = Future<String?> Function(String title, String body, DateTime dueAt);

/// Asistanın (Claude ya da çevrimdışı ayrıştırıcı) ürettiği eylemleri
/// veritabanına uygular ve kullanıcıya gösterilecek kısa bir özet döner.
Future<List<String>> applyAiActions(
  Database db,
  List<AiAction> actions, {
  required ReminderScheduler scheduleReminder,
}) async {
  final notes = NotesRepository(db);
  final reminders = RemindersRepository(db);
  final processes = ProcessesRepository(db);
  final done = <String>[];

  for (final a in actions) {
    switch (a.type) {
      case AiActionType.createNote:
        await notes.createNote(title: a.title.isNotEmpty ? a.title : 'Not', content: a.content);
        done.add('📝 Not eklendi: ${a.title}');
      case AiActionType.createReminder:
        var due = a.dueAt != null ? DateTime.tryParse(a.dueAt!) : null;
        due ??= DateTime.now().add(const Duration(hours: 1));
        final notificationId = await scheduleReminder(a.title, a.content, due);
        await reminders.createReminder(
          title: a.title,
          body: a.content,
          dueAt: due.toIso8601String(),
          notificationId: notificationId,
        );
        done.add('⏰ Hatırlatma kuruldu: ${a.title} — ${formatRelative(due.toIso8601String())}');
      case AiActionType.createProcess:
        await processes.createProcess(title: a.title, description: a.content, steps: a.steps);
        done.add('🗂️ Süreç oluşturuldu: ${a.title} (${a.steps.length} adım)');
    }
  }
  return done;
}

/// Çevrimdışı ayrıştırıcı sonucunu AiAction biçimine çevirir.
List<AiAction> intentToActions(ParsedIntent intent) {
  switch (intent.type) {
    case IntentType.createReminder:
      return [
        AiAction(
          type: AiActionType.createReminder,
          title: intent.title,
          content: '',
          dueAt: intent.due!.toIso8601String(),
          steps: const [],
        ),
      ];
    case IntentType.createNote:
      return [
        AiAction(type: AiActionType.createNote, title: intent.title, content: intent.content, dueAt: null, steps: const []),
      ];
    case IntentType.createProcess:
      return [
        AiAction(type: AiActionType.createProcess, title: intent.title, content: '', dueAt: null, steps: intent.steps),
      ];
    default:
      return const [];
  }
}
