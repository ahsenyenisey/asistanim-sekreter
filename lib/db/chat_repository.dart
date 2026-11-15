import 'package:sqflite_common_ffi/sqflite_ffi.dart' show Database;

import 'models.dart';

class ChatRepository {
  final Database db;
  const ChatRepository(this.db);

  Future<List<ChatMessage>> listMessages({int limit = 100}) async {
    final rows = await db.query('chat_messages', orderBy: 'id DESC', limit: limit);
    return rows.reversed.map(ChatMessage.fromMap).toList();
  }

  Future<int> addMessage(ChatRole role, String content) async {
    return db.insert('chat_messages', {
      'role': role.name,
      'content': content,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> clear() async {
    await db.delete('chat_messages');
  }
}
