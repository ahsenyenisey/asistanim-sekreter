import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

/// Veri yedekleme: tüm tablolar tek bir JSON dosyasına yazılır ve sistem
/// paylaşım menüsüyle dışa aktarılır (Drive, e-posta, AirDrop...).
/// Geri yükleme için aynı dosya seçilir.

Future<Map<String, dynamic>> buildBackup(Database db) async {
  final notes = await db.query('notes');
  final reminders = await db.query('reminders');
  final processes = await db.query('processes');
  final steps = await db.query('process_steps');
  return {
    'app': 'asistanim',
    'version': 1,
    'exported_at': DateTime.now().toIso8601String(),
    'notes': notes,
    'reminders': reminders,
    'processes': processes,
    'process_steps': steps,
  };
}

Future<String> exportBackup(Database db) async {
  final payload = await buildBackup(db);
  final stamp = (payload['exported_at'] as String).replaceAll(RegExp(r'[:.]'), '-');
  final dir = await getTemporaryDirectory();
  final file = File(p.join(dir.path, 'asistanim-yedek-$stamp.json'));
  await file.writeAsString(const JsonEncoder.withIndent('  ').convert(payload));
  await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], subject: 'Asistanım yedeği'));
  return file.path;
}

bool validateBackup(Object? data) {
  if (data is! Map) return false;
  return data['app'] == 'asistanim' && data['notes'] is List && data['reminders'] is List && data['processes'] is List;
}

class ImportSummary {
  final int notes;
  final int reminders;
  final int processes;
  const ImportSummary(this.notes, this.reminders, this.processes);
}

Future<ImportSummary> importBackup(Database db, Map<String, dynamic> payload) async {
  var notesCount = 0;
  var remindersCount = 0;
  var processesCount = 0;

  await db.transaction((txn) async {
    for (final n in (payload['notes'] as List).cast<Map<String, dynamic>>()) {
      await txn.insert('notes', {
        'title': n['title'],
        'content': n['content'] ?? '',
        'image_uri': null,
        'pinned': n['pinned'] ?? 0,
        'created_at': n['created_at'],
        'updated_at': n['updated_at'],
      });
      notesCount++;
    }
    for (final r in (payload['reminders'] as List).cast<Map<String, dynamic>>()) {
      await txn.insert('reminders', {
        'title': r['title'],
        'body': r['body'] ?? '',
        'due_at': r['due_at'],
        'notification_id': null,
        'done': r['done'] ?? 0,
        'created_at': r['created_at'],
      });
      remindersCount++;
    }
    final idMap = <int, int>{};
    for (final pr in (payload['processes'] as List).cast<Map<String, dynamic>>()) {
      final newId = await txn.insert('processes', {
        'title': pr['title'],
        'description': pr['description'] ?? '',
        'status': pr['status'] ?? 'active',
        'created_at': pr['created_at'],
        'updated_at': pr['updated_at'],
      });
      idMap[pr['id'] as int] = newId;
      processesCount++;
    }
    for (final s in ((payload['process_steps'] as List?) ?? const []).cast<Map<String, dynamic>>()) {
      final newId = idMap[s['process_id']];
      if (newId == null) continue;
      await txn.insert('process_steps', {
        'process_id': newId,
        'title': s['title'],
        'position': s['position'],
        'done': s['done'] ?? 0,
      });
    }
  });

  return ImportSummary(notesCount, remindersCount, processesCount);
}

Future<Map<String, dynamic>?> pickAndReadBackup() async {
  final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
  if (result == null || result.files.single.path == null) return null;
  final text = await File(result.files.single.path!).readAsString();
  final data = jsonDecode(text);
  if (!validateBackup(data)) {
    throw const FormatException('Dosya geçerli bir Asistanım yedeği değil.');
  }
  return data as Map<String, dynamic>;
}
