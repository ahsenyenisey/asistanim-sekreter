import 'package:sqflite_common_ffi/sqflite_ffi.dart' show Database;

import 'models.dart';

const _progressSql = '''
  SELECT p.*,
    (SELECT COUNT(*) FROM process_steps s WHERE s.process_id = p.id) AS total_steps,
    (SELECT COUNT(*) FROM process_steps s WHERE s.process_id = p.id AND s.done = 1) AS done_steps
  FROM processes p
''';

class ProcessesRepository {
  final Database db;
  const ProcessesRepository(this.db);

  String get _now => DateTime.now().toIso8601String();

  Future<List<ProcessItem>> listProcesses({ProcessStatus? status}) async {
    List<Map<String, Object?>> rows;
    if (status != null) {
      rows = await db.rawQuery('$_progressSql WHERE p.status = ? ORDER BY p.updated_at DESC', [status.name]);
    } else {
      rows = await db.rawQuery(
        "$_progressSql ORDER BY CASE p.status WHEN 'active' THEN 0 WHEN 'done' THEN 1 ELSE 2 END, p.updated_at DESC",
      );
    }
    return rows.map(ProcessItem.fromMap).toList();
  }

  Future<ProcessItem?> getProcess(int id) async {
    final rows = await db.rawQuery('$_progressSql WHERE p.id = ?', [id]);
    return rows.isEmpty ? null : ProcessItem.fromMap(rows.first);
  }

  Future<List<ProcessStep>> listSteps(int processId) async {
    final rows = await db.query(
      'process_steps',
      where: 'process_id = ?',
      whereArgs: [processId],
      orderBy: 'position ASC',
    );
    return rows.map(ProcessStep.fromMap).toList();
  }

  Future<int> createProcess({required String title, String description = '', List<String> steps = const []}) async {
    final ts = _now;
    late int id;
    await db.transaction((txn) async {
      id = await txn.insert('processes', {
        'title': title,
        'description': description,
        'status': ProcessStatus.active.name,
        'created_at': ts,
        'updated_at': ts,
      });
      final clean = steps.map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      for (var i = 0; i < clean.length; i++) {
        await txn.insert('process_steps', {'process_id': id, 'title': clean[i], 'position': i});
      }
    });
    return id;
  }

  Future<void> updateProcess(int id, {required String title, required String description}) async {
    await db.update(
      'processes',
      {'title': title, 'description': description, 'updated_at': _now},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> setStatus(int id, ProcessStatus status) async {
    await db.update(
      'processes',
      {'status': status.name, 'updated_at': _now},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteProcess(int id) async {
    await db.transaction((txn) async {
      await txn.delete('process_steps', where: 'process_id = ?', whereArgs: [id]);
      await txn.delete('processes', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<int> addStep(int processId, String title) async {
    final r = await db.rawQuery('SELECT MAX(position) AS m FROM process_steps WHERE process_id = ?', [processId]);
    final maxPos = (r.first['m'] as int?) ?? -1;
    final id = await db.insert('process_steps', {'process_id': processId, 'title': title, 'position': maxPos + 1});
    await db.update('processes', {'updated_at': _now}, where: 'id = ?', whereArgs: [processId]);
    return id;
  }

  Future<void> setStepDone(int stepId, bool done) async {
    await db.update('process_steps', {'done': done ? 1 : 0}, where: 'id = ?', whereArgs: [stepId]);
  }

  Future<void> deleteStep(int stepId) async {
    await db.delete('process_steps', where: 'id = ?', whereArgs: [stepId]);
  }

  Future<int> countActive() async {
    final r = await db.rawQuery("SELECT COUNT(*) AS c FROM processes WHERE status = 'active'");
    return (r.first.values.first as int?) ?? 0;
  }
}
