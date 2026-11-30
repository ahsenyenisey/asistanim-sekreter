import 'package:asistanim/db/database.dart';
import 'package:asistanim/db/notes_repository.dart';
import 'package:asistanim/db/processes_repository.dart';
import 'package:asistanim/db/reminders_repository.dart';
import 'package:asistanim/services/actions_service.dart';
import 'package:asistanim/services/ai_service.dart';
import 'package:asistanim/utils/nlp.dart';
import 'package:test/test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Database> newTestDb() => openAppDatabase(path: inMemoryDatabasePath);

/// Test ortamında gerçek bildirim eklentisine dokunmadan sahte bir zamanlayıcı.
Future<String?> fakeScheduler(String title, String body, DateTime due) async => 'fake-notification-id';

void main() {
  group('applyAiActions', () {
    test('Claude eylemlerini veritabanına uygular', () async {
      final db = await newTestDb();
      final summary = await applyAiActions(
        db,
        [
          const AiAction(type: AiActionType.createNote, title: 'Fikir', content: 'uygulama ikonu', dueAt: null, steps: []),
          const AiAction(type: AiActionType.createReminder, title: 'Dişçi', content: '', dueAt: '2099-01-01T15:00:00+03:00', steps: []),
          const AiAction(type: AiActionType.createProcess, title: 'Taşınma', content: '', dueAt: null, steps: ['Kutu al', 'Nakliye']),
        ],
        scheduleReminder: fakeScheduler,
      );
      expect(summary.length, 3);
      expect((await NotesRepository(db).listNotes()).first.title, 'Fikir');
      final reminders = await RemindersRepository(db).listReminders();
      expect(reminders.first.title, 'Dişçi');
      expect(reminders.first.notificationId, 'fake-notification-id');
      final processes = await ProcessesRepository(db).listProcesses();
      expect(processes.first.title, 'Taşınma');
      expect(processes.first.totalSteps, 2);
      expect((await ProcessesRepository(db).listSteps(processes.first.id)).map((s) => s.title), ['Kutu al', 'Nakliye']);
      await db.close();
    });

    test('geçersiz tarihte 1 saat sonrasına düşer', () async {
      final db = await newTestDb();
      await applyAiActions(
        db,
        [const AiAction(type: AiActionType.createReminder, title: 'X', content: '', dueAt: 'tarih değil', steps: [])],
        scheduleReminder: fakeScheduler,
      );
      final r = (await RemindersRepository(db).listReminders()).first;
      expect(DateTime.parse(r.dueAt).isAfter(DateTime.now()), isTrue);
      await db.close();
    });
  });

  group('çevrimdışı akış: parseIntent -> intentToActions -> applyAiActions', () {
    test('uçtan uca hatırlatma oluşturur', () async {
      final db = await newTestDb();
      final intent = parseIntent('yarın 15:00 dişçi randevusu hatırlat', now: DateTime(2026, 10, 1, 10, 0));
      final actions = intentToActions(intent);
      expect(actions.first.type, AiActionType.createReminder);
      await applyAiActions(db, actions, scheduleReminder: fakeScheduler);
      final r = (await RemindersRepository(db).listReminders()).first;
      expect(r.title.toLowerCase(), contains('dişçi'));
      expect(DateTime.parse(r.dueAt).hour, 15);
      await db.close();
    });

    test('süreç cümlesinden adımlar çıkar', () async {
      final db = await newTestDb();
      final actions = intentToActions(parseIntent('Süreç: Vize başvurusu - evrak, form, randevu'));
      await applyAiActions(db, actions, scheduleReminder: fakeScheduler);
      final p = (await ProcessesRepository(db).listProcesses()).first;
      expect(p.totalSteps, 3);
      await db.close();
    });
  });
}
