import 'package:sqflite_common_ffi/sqflite_ffi.dart' show Database, ConflictAlgorithm;

/// Küçük, hassas olmayan ayarlar SQLite'ta tutulur. API anahtarı FlutterSecureStorage'tadır.
class SettingsRepository {
  final Database db;
  const SettingsRepository(this.db);

  Future<String?> get(String key) async {
    final rows = await db.query('settings', where: 'key = ?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> set(String key, String value) async {
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

class SettingKeys {
  static const userName = 'user_name';
  static const model = 'ai_model';
  static const voiceReplies = 'voice_replies';
}
