import 'package:sqflite_common_ffi/sqflite_ffi.dart' show Database;

import 'models.dart';

class RemindersRepository {
  final Database db;
  const RemindersRepository(this.db);

  String get _now => DateTime.now().toIso8601String();

  Future<List<Reminder>> listReminders({bool includeDone = true}) async {
    final rows = includeDone
        ? await db.query('reminders', orderBy: 'done ASC, due_at ASC')
        : await db.query('reminders', where: 'done = 0', orderBy: 'due_at ASC');
    return rows.map(Reminder.fromMap).toList();
  }

  Future<List<Reminder>> listBetween(String fromIso, String toIso) async {
    final rows = await db.query(
      'reminders',
      where: 'due_at >= ? AND due_at < ?',
      whereArgs: [fromIso, toIso],
      orderBy: 'due_at ASC',
    );
    return rows.map(Reminder.fromMap).toList();
  }

  Future<List<Reminder>> listOverdue(String nowIso) async {
    final rows = await db.query(
      'reminders',
      where: 'done = 0 AND due_at < ?',
      whereArgs: [nowIso],
      orderBy: 'due_at ASC',
    );
    return rows.map(Reminder.fromMap).toList();
  }

  Future<Reminder?> getReminder(int id) async {
    final rows = await db.query('reminders', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Reminder.fromMap(rows.first);
  }

  Future<int> createReminder({
    required String title,
    String body = '',
    required String dueAt,
    String? notificationId,
  }) async {
    return db.insert('reminders', {
      'title': title,
      'body': body,
      'due_at': dueAt,
      'notification_id': notificationId,
      'created_at': _now,
    });
  }

  Future<void> updateReminder(
    int id, {
    required String title,
    required String body,
    required String dueAt,
    String? notificationId,
  }) async {
    await db.update(
      'reminders',
      {'title': title, 'body': body, 'due_at': dueAt, 'notification_id': notificationId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> setDone(int id, bool done) async {
    await db.update('reminders', {'done': done ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteReminder(int id) async {
    await db.delete('reminders', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countPending() async {
    final r = await db.rawQuery('SELECT COUNT(*) AS c FROM reminders WHERE done = 0');
    return (r.first.values.first as int?) ?? 0;
  }
}
