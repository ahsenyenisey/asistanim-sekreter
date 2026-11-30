import 'package:asistanim/db/chat_repository.dart';
import 'package:asistanim/db/database.dart';
import 'package:asistanim/db/models.dart';
import 'package:asistanim/db/notes_repository.dart';
import 'package:asistanim/db/processes_repository.dart';
import 'package:asistanim/db/reminders_repository.dart';
import 'package:asistanim/db/settings_repository.dart';
import 'package:test/test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Database> newTestDb() => openAppDatabase(path: inMemoryDatabasePath);

void main() {
  group('schema', () {
    test('tüm tablolar oluşur', () async {
      final db = await newTestDb();
      final tables = await db.rawQuery("SELECT name FROM sqlite_master WHERE type='table' ORDER BY name");
      final names = tables.map((t) => t['name'] as String).toList();
      expect(names, containsAll(['notes', 'reminders', 'processes', 'process_steps', 'chat_messages', 'settings']));
      await db.close();
    });
  });

  group('notes', () {
    test('CRUD, arama ve sabitleme', () async {
      final db = await newTestDb();
      final repo = NotesRepository(db);
      final id = await repo.createNote(title: 'Market', content: 'süt, ekmek');
      await repo.createNote(title: 'Ders notu', content: 'Flutter');
      expect(await repo.countNotes(), 2);
      expect((await repo.listNotes(search: 'ekmek')).map((n) => n.title), ['Market']);

      await repo.updateNote(id, title: 'Market 2', content: 'yumurta', imageUri: 'file://x.jpg');
      final n = await repo.getNote(id);
      expect(n!.title, 'Market 2');
      expect(n.content, 'yumurta');
      expect(n.imageUri, 'file://x.jpg');

      await repo.togglePin(id);
      expect((await repo.listNotes()).first.id, id); // sabitlenen üste gelir
      expect((await repo.getNote(id))!.pinned, isTrue);

      await repo.deleteNote(id);
      expect(await repo.countNotes(), 1);
      await db.close();
    });
  });

  group('reminders', () {
    test('tarih aralığı, gecikmiş ve tamamlandı sorguları', () async {
      final db = await newTestDb();
      final repo = RemindersRepository(db);
      final todayId = await repo.createReminder(title: 'Bugün', dueAt: DateTime(2026, 10, 1, 15, 0).toIso8601String());
      await repo.createReminder(title: 'Dün', dueAt: DateTime(2026, 9, 30, 9, 0).toIso8601String());
      await repo.createReminder(title: 'Yarın', dueAt: DateTime(2026, 10, 2, 9, 0).toIso8601String(), notificationId: 'n1');

      final from = DateTime(2026, 10, 1).toIso8601String();
      final to = DateTime(2026, 10, 2).toIso8601String();
      expect((await repo.listBetween(from, to)).map((r) => r.title), ['Bugün']);
      expect((await repo.listOverdue(from)).map((r) => r.title), ['Dün']);
      expect(await repo.countPending(), 3);

      await repo.setDone(todayId, true);
      expect(await repo.countPending(), 2);
      expect((await repo.listReminders(includeDone: false)).map((r) => r.title), ['Dün', 'Yarın']);
      expect((await repo.listReminders()).last.title, 'Bugün'); // tamamlananlar sona
      await db.close();
    });
  });

  group('processes', () {
    test('adımlarla oluşturma, ilerleme ve silme (transaction)', () async {
      final db = await newTestDb();
      final repo = ProcessesRepository(db);
      final id = await repo.createProcess(title: 'Vize', description: 'd', steps: ['Evrak', ' Form ', '', 'Randevu']);
      var steps = await repo.listSteps(id);
      expect(steps.map((s) => s.title), ['Evrak', 'Form', 'Randevu']);
      expect(steps.map((s) => s.position), [0, 1, 2]);

      await repo.setStepDone(steps[0].id, true);
      var list = await repo.listProcesses(status: ProcessStatus.active);
      expect(list.first.totalSteps, 3);
      expect(list.first.doneSteps, 1);

      final newStepId = await repo.addStep(id, 'Ödeme');
      steps = await repo.listSteps(id);
      expect(steps.last.id, newStepId);
      expect(steps.last.position, 3);

      await repo.deleteStep(newStepId);
      await repo.setStatus(id, ProcessStatus.done);
      expect((await repo.listProcesses(status: ProcessStatus.done)).length, 1);
      expect((await repo.listProcesses(status: ProcessStatus.active)).length, 0);
      list = await repo.listProcesses();
      expect(list.first.status, ProcessStatus.done);

      await repo.deleteProcess(id);
      expect(await repo.listProcesses(), isEmpty);
      expect(await repo.listSteps(id), isEmpty);
      await db.close();
    });
  });

  group('chat & settings', () {
    test('sohbet mesajları kronolojik döner ve temizlenir', () async {
      final db = await newTestDb();
      final repo = ChatRepository(db);
      await repo.addMessage(ChatRole.user, 'merhaba');
      await repo.addMessage(ChatRole.assistant, 'selam');
      expect((await repo.listMessages()).map((m) => m.content), ['merhaba', 'selam']);
      await repo.clear();
      expect(await repo.listMessages(), isEmpty);
      await db.close();
    });
    test('ayar upsert', () async {
      final db = await newTestDb();
      final repo = SettingsRepository(db);
      expect(await repo.get('user_name'), isNull);
      await repo.set('user_name', 'Ahsen');
      await repo.set('user_name', 'Ahsen Y.');
      expect(await repo.get('user_name'), 'Ahsen Y.');
      await db.close();
    });
  });
}
