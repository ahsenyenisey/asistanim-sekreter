import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../db/app_database.dart';
import '../db/models.dart';
import '../db/notes_repository.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _searchCtrl = TextEditingController();
  late Future<List<Note>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.listNotes();
  }

  NotesRepository get _repo => NotesRepository(AppDatabase.instance);

  Future<void> _reload() async {
    final next = _repo.listNotes(search: _searchCtrl.text);
    // Ok fonksiyon atanan Future'ı döndürür; setState bunu hata sayıp
    // yeniden çizimi iptal eder. Bu yüzden blok gövde kullanılır.
    setState(() {
      _future = next;
    });
    await next;
  }

  Future<void> _delete(Note n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Notu sil'),
        content: Text('"${n.title}" silinsin mi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok == true) {
      await _repo.deleteNote(n.id);
      await _reload();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
              child: TextField(
                controller: _searchCtrl,
                decoration: const InputDecoration(hintText: 'Notlarda ara...'),
                onSubmitted: (_) => _reload(),
                onChanged: (_) => _reload(),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Note>>(
                future: _future,
                builder: (context, snap) {
                  final notes = snap.data ?? const <Note>[];
                  if (snap.connectionState == ConnectionState.done && notes.isEmpty) {
                    return const EmptyState(
                      icon: Icons.description_outlined,
                      title: 'Henüz not yok',
                      hint: 'Sağ alttaki + ile ilk notunu ekle.',
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, 100),
                    itemCount: notes.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, i) {
                      final n = notes[i];
                      return AppCard(
                        onTap: () => context.push('/not/${n.id}'),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (n.imageUri != null) ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(File(n.imageUri!), width: 56, height: 56, fit: BoxFit.cover),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (n.pinned) ...[
                                        Icon(Icons.push_pin, size: 14, color: c.warning),
                                        const SizedBox(width: 4),
                                      ],
                                      Expanded(
                                        child: Text(n.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontWeight: FontWeight.w600)),
                                      ),
                                    ],
                                  ),
                                  if (n.content.isNotEmpty)
                                    Text(n.content,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(color: c.textSecondary, fontSize: 13)),
                                  const SizedBox(height: 4),
                                  Text(formatRelative(n.updatedAt), style: TextStyle(color: c.textSecondary, fontSize: 12)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(n.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                                  color: n.pinned ? c.warning : c.textSecondary),
                              onPressed: () async {
                                await _repo.togglePin(n.id);
                                await _reload();
                              },
                            ),
                            IconButton(icon: Icon(Icons.delete_outline, color: c.danger), onPressed: () => _delete(n)),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await context.push('/not/yeni');
          await _reload();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
