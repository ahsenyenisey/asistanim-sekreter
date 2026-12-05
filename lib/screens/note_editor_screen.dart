import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../db/app_database.dart';
import '../db/notes_repository.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';

class NoteEditorScreen extends StatefulWidget {
  final String id;
  const NoteEditorScreen({super.key, required this.id});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final bool _isNew = widget.id == 'yeni';
  int? get _noteId => _isNew ? null : int.parse(widget.id);

  NotesRepository get _repo => NotesRepository(AppDatabase.instance);

  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  String? _imageUri;
  String _meta = '';
  bool _saving = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (_noteId != null) {
      _repo.getNote(_noteId!).then((n) {
        if (n == null || !mounted) return;
        setState(() {
          _titleCtrl.text = n.title;
          _contentCtrl.text = n.content;
          _imageUri = n.imageUri;
          _meta = 'Oluşturuldu: ${formatDateTime(n.createdAt)} · Güncellendi: ${formatDateTime(n.updatedAt)}';
          _loaded = true;
        });
      });
    } else {
      _loaded = true;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(source: source, imageQuality: 70);
      if (picked != null) setState(() => _imageUri = picked.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Görsel alınamadı: $e')));
    }
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim().isNotEmpty
        ? _titleCtrl.text.trim()
        : (_contentCtrl.text.trim().split('\n').first.isNotEmpty
            ? _contentCtrl.text.trim().split('\n').first.substring(0, _contentCtrl.text.trim().split('\n').first.length.clamp(0, 60))
            : 'Adsız not');
    setState(() => _saving = true);
    try {
      if (_noteId == null) {
        await _repo.createNote(title: title, content: _contentCtrl.text.trim(), imageUri: _imageUri);
      } else {
        await _repo.updateNote(_noteId!, title: title, content: _contentCtrl.text.trim(), imageUri: _imageUri);
      }
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    if (_noteId == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Notu sil'),
        content: const Text('Bu not kalıcı olarak silinecek.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok == true) {
      await _repo.deleteNote(_noteId!);
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'Yeni Not' : 'Notu Düzenle'),
        actions: [if (_noteId != null) IconButton(icon: Icon(Icons.delete_outline, color: c.danger), onPressed: _delete)],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  TextField(controller: _titleCtrl, autofocus: _isNew, decoration: const InputDecoration(labelText: 'Başlık', hintText: 'Not başlığı')),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _contentCtrl,
                    maxLines: 8,
                    minLines: 6,
                    decoration: const InputDecoration(labelText: 'İçerik', hintText: 'Aklındakileri yaz...', alignLabelWithHint: true),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (_imageUri != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Image.file(File(_imageUri!), width: double.infinity, height: 220, fit: BoxFit.cover),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppButton(title: 'Görseli kaldır', icon: Icons.close, variant: AppButtonVariant.danger, onPressed: () => setState(() => _imageUri = null)),
                  ] else
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(title: 'Fotoğraf çek', icon: Icons.camera_alt_outlined, variant: AppButtonVariant.secondary, onPressed: () => _pickImage(ImageSource.camera)),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(title: 'Galeriden seç', icon: Icons.image_outlined, variant: AppButtonVariant.secondary, onPressed: () => _pickImage(ImageSource.gallery)),
                        ),
                      ],
                    ),
                  if (_meta.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(_meta, style: TextStyle(color: c.textSecondary, fontSize: 13)),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  AppButton(title: 'Kaydet', icon: Icons.check, loading: _saving, onPressed: _save),
                ],
              ),
            ),
    );
  }
}
