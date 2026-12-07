import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../db/app_database.dart';
import '../db/reminders_repository.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';

class ReminderEditorScreen extends StatefulWidget {
  final String id;

  /// Bildirim servisi; verilmezse `NotificationService.instance` kullanılır.
  /// Testlerde gerçek bildirim eklentisine dokunmamak için sahtesi verilir.
  final NotificationService? notifications;
  const ReminderEditorScreen({super.key, required this.id, this.notifications});

  @override
  State<ReminderEditorScreen> createState() => _ReminderEditorScreenState();
}

class _ReminderEditorScreenState extends State<ReminderEditorScreen> {
  late final bool _isNew = widget.id == 'yeni';
  int? get _reminderId => _isNew ? null : int.parse(widget.id);

  RemindersRepository get _repo => RemindersRepository(AppDatabase.instance);
  NotificationService get _notifications => widget.notifications ?? NotificationService.instance;

  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  DateTime _due = DateTime.now().add(const Duration(hours: 1));
  String? _existingNotificationId;
  bool _saving = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (_reminderId != null) {
      _repo.getReminder(_reminderId!).then((r) {
        if (r == null || !mounted) return;
        setState(() {
          _titleCtrl.text = r.title;
          _bodyCtrl.text = r.body;
          _due = DateTime.parse(r.dueAt);
          _existingNotificationId = r.notificationId;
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
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _due = DateTime(picked.year, picked.month, picked.day, _due.hour, _due.minute));
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_due));
    if (picked != null) {
      setState(() => _due = DateTime(_due.year, _due.month, _due.day, picked.hour, picked.minute));
    }
  }

  void _quick(Duration? delta) {
    setState(() {
      if (delta != null) {
        _due = DateTime.now().add(delta);
      } else {
        final tomorrow = DateTime.now().add(const Duration(days: 1));
        _due = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 9, 0);
      }
    });
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hatırlatma için kısa bir başlık yaz.')));
      return;
    }
    setState(() => _saving = true);
    try {
      final granted = await _notifications.ensurePermission();
      if (!granted && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Bildirim izni yok: hatırlatma kaydedilecek ama bildirim gönderilemeyecek.')));
      }
      await _notifications.cancel(_existingNotificationId);
      final notificationId = await _notifications.scheduleReminder(_titleCtrl.text.trim(), _bodyCtrl.text.trim(), _due);
      if (_reminderId == null) {
        await _repo.createReminder(
          title: _titleCtrl.text.trim(),
          body: _bodyCtrl.text.trim(),
          dueAt: _due.toIso8601String(),
          notificationId: notificationId,
        );
      } else {
        await _repo.updateReminder(
          _reminderId!,
          title: _titleCtrl.text.trim(),
          body: _bodyCtrl.text.trim(),
          dueAt: _due.toIso8601String(),
          notificationId: notificationId,
        );
      }
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    if (_reminderId == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hatırlatmayı sil'),
        content: const Text('Bu hatırlatma ve bildirimi silinecek.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok == true) {
      await _notifications.cancel(_existingNotificationId);
      await _repo.deleteReminder(_reminderId!);
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final inPast = isOverdue(_due.toIso8601String());
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'Yeni Hatırlatma' : 'Hatırlatmayı Düzenle'),
        actions: [if (_reminderId != null) IconButton(icon: Icon(Icons.delete_outline, color: c.danger), onPressed: _delete)],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  TextField(controller: _titleCtrl, autofocus: _isNew, decoration: const InputDecoration(labelText: 'Başlık', hintText: 'Ör. Dişçi randevusu')),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _bodyCtrl,
                    maxLines: 4,
                    minLines: 3,
                    decoration: const InputDecoration(labelText: 'Açıklama (isteğe bağlı)', hintText: 'Adres, hazırlık notu...', alignLabelWithHint: true),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Ne zaman?', style: TextStyle(color: c.textSecondary, fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: OutlinedButton(onPressed: _pickDate, child: Text(formatDate(_due))),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: OutlinedButton(onPressed: _pickTime, child: Text(formatTime(_due)))),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(child: AppButton(title: '+1 saat', variant: AppButtonVariant.secondary, onPressed: () => _quick(const Duration(hours: 1)))),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: AppButton(title: '+3 saat', variant: AppButtonVariant.secondary, onPressed: () => _quick(const Duration(hours: 3)))),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: AppButton(title: 'Yarın 09:00', variant: AppButtonVariant.secondary, onPressed: () => _quick(null))),
                    ],
                  ),
                  if (inPast) ...[
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      background: c.warningSoft,
                      child: Text('Seçilen zaman geçmişte. Kayıt yapılır ama bildirim planlanmaz.', style: TextStyle(color: c.warning)),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  AppButton(title: 'Kaydet', icon: Icons.alarm, loading: _saving, onPressed: _save),
                ],
              ),
            ),
    );
  }
}
