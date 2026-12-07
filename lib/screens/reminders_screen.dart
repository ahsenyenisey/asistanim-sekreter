import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../db/app_database.dart';
import '../db/models.dart';
import '../db/reminders_repository.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';

class RemindersScreen extends StatefulWidget {
  /// Bildirim servisi; verilmezse `NotificationService.instance` kullanılır.
  /// Testlerde gerçek bildirim eklentisine dokunmamak için sahtesi verilir.
  final NotificationService? notifications;
  const RemindersScreen({super.key, this.notifications});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  bool _showDone = false;
  late Future<List<Reminder>> _future;

  RemindersRepository get _repo => RemindersRepository(AppDatabase.instance);
  NotificationService get _notifications => widget.notifications ?? NotificationService.instance;

  @override
  void initState() {
    super.initState();
    _future = _repo.listReminders(includeDone: _showDone);
  }

  Future<void> _reload() async {
    final next = _repo.listReminders(includeDone: _showDone);
    // Ok fonksiyon atanan Future'ı döndürür; setState bunu hata sayar.
    setState(() {
      _future = next;
    });
    await next;
  }

  Future<void> _toggle(Reminder r) async {
    if (!r.done) await _notifications.cancel(r.notificationId);
    await _repo.setDone(r.id, !r.done);
    await _reload();
  }

  Future<void> _delete(Reminder r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hatırlatmayı sil'),
        content: Text('"${r.title}" silinsin mi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok == true) {
      await _notifications.cancel(r.notificationId);
      await _repo.deleteReminder(r.id);
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FutureBuilder<List<Reminder>>(
                    future: _future,
                    builder: (context, snap) {
                      final pending = (snap.data ?? const []).where((r) => !r.done).length;
                      return Text('$pending bekleyen', style: TextStyle(color: c.textSecondary));
                    },
                  ),
                  AppButton(
                    title: _showDone ? 'Tamamlananları gizle' : 'Tamamlananları göster',
                    variant: AppButtonVariant.ghost,
                    onPressed: () {
                      setState(() => _showDone = !_showDone);
                      _reload();
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Reminder>>(
                future: _future,
                builder: (context, snap) {
                  final reminders = snap.data ?? const <Reminder>[];
                  if (snap.connectionState == ConnectionState.done && reminders.isEmpty) {
                    return const EmptyState(
                      icon: Icons.alarm_outlined,
                      title: 'Hatırlatma yok',
                      hint: "+ ile ekle ya da Asistan'a 'yarın 9'da toplantı' yaz.",
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, 100),
                    itemCount: reminders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, i) {
                      final r = reminders[i];
                      final overdue = !r.done && isOverdue(r.dueAt);
                      return AppCard(
                        onTap: () => context.push('/hatirlatma/${r.id}'),
                        child: Row(
                          children: [
                            IconButton(
                              icon: Icon(r.done ? Icons.check_circle : Icons.circle_outlined, color: r.done ? c.success : c.textSecondary, size: 26),
                              onPressed: () => _toggle(r),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r.title, style: TextStyle(fontWeight: FontWeight.w600, decoration: r.done ? TextDecoration.lineThrough : null)),
                                  if (r.body.isNotEmpty)
                                    Text(r.body, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: c.textSecondary, fontSize: 13)),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      AppChip(text: formatRelative(r.dueAt), tone: r.done ? 'success' : (overdue ? 'danger' : 'primary')),
                                      if (!r.done && r.notificationId == null) ...[
                                        const SizedBox(width: 6),
                                        const AppChip(text: 'Bildirim yok', tone: 'warning'),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(icon: Icon(Icons.delete_outline, color: c.danger), onPressed: () => _delete(r)),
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
          await context.push('/hatirlatma/yeni');
          await _reload();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
