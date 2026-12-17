import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../db/app_database.dart';
import '../db/models.dart';
import '../db/notes_repository.dart';
import '../db/processes_repository.dart';
import '../db/reminders_repository.dart';
import '../db/settings_repository.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';

class _Dashboard {
  final String? userName;
  final List<Reminder> today;
  final List<Reminder> overdue;
  final List<ProcessItem> processes;
  final List<Note> notes;
  final int noteCount;
  final int processCount;

  const _Dashboard({
    this.userName,
    this.today = const [],
    this.overdue = const [],
    this.processes = const [],
    this.notes = const [],
    this.noteCount = 0,
    this.processCount = 0,
  });
}

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> with WidgetsBindingObserver {
  late Future<_Dashboard> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Dashboard> _load() async {
    final db = AppDatabase.instance;
    final notesRepo = NotesRepository(db);
    final remindersRepo = RemindersRepository(db);
    final processesRepo = ProcessesRepository(db);
    final settingsRepo = SettingsRepository(db);

    final now = DateTime.now();
    final from = startOfDay(now).toIso8601String();
    final to = addDays(startOfDay(now), 1).toIso8601String();

    final userName = await settingsRepo.get(SettingKeys.userName);
    final today = await remindersRepo.listBetween(from, to);
    final overdue = await remindersRepo.listOverdue(from);
    final processes = await processesRepo.listProcesses(status: ProcessStatus.active);
    final notes = await notesRepo.listNotes();
    final noteCount = await notesRepo.countNotes();
    final processCount = await processesRepo.countActive();

    return _Dashboard(
      userName: userName,
      today: today,
      overdue: overdue,
      processes: processes.take(3).toList(),
      notes: notes.take(3).toList(),
      noteCount: noteCount,
      processCount: processCount,
    );
  }

  Future<void> _reload() async {
    final next = _load();
    // Ok fonksiyon atanan Future'ı döndürür; setState bunu hata sayıp
    // yeniden çizimi iptal eder. Bu yüzden blok gövde kullanılır.
    setState(() {
      _future = next;
    });
    await next;
  }

  Future<void> _complete(Reminder r) async {
    await NotificationService.instance.cancel(r.notificationId);
    await RemindersRepository(AppDatabase.instance).setDone(r.id, true);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final now = DateTime.now();
    final hour = now.hour;
    final greeting = hour < 12 ? 'Günaydın' : (hour < 18 ? 'İyi günler' : 'İyi akşamlar');

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<_Dashboard>(
          future: _future,
          builder: (context, snap) {
            final data = snap.data ?? const _Dashboard();
            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$greeting${data.userName != null && data.userName!.isNotEmpty ? ', ${data.userName}' : ''}',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text('${formatDayName(now)}, ${formatDate(now)}',
                                style: TextStyle(color: c.textSecondary)),
                          ],
                        ),
                      ),
                      IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () => context.push('/ayarlar')),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      _StatCard(value: data.today.length, label: 'Bugün', color: c.primary),
                      const SizedBox(width: AppSpacing.sm),
                      _StatCard(value: data.overdue.length, label: 'Gecikmiş', color: data.overdue.isNotEmpty ? c.danger : c.success),
                      const SizedBox(width: AppSpacing.sm),
                      _StatCard(value: data.processCount, label: 'Süreç', color: c.warning),
                      const SizedBox(width: AppSpacing.sm),
                      _StatCard(value: data.noteCount, label: 'Not', color: c.text),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    background: c.primarySoft,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Asistana sor', style: TextStyle(color: c.primary, fontWeight: FontWeight.w600, fontSize: 16)),
                              Text('"Yarın 15:00 dişçi" yaz, gerisini o halletsin.', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                            ],
                          ),
                        ),
                        AppButton(title: 'Aç', icon: Icons.auto_awesome, onPressed: () => context.go('/asistan')),
                      ],
                    ),
                  ),
                  if (data.overdue.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text('Gecikmiş', style: TextStyle(color: c.danger, fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: AppSpacing.sm),
                    for (final r in data.overdue) ...[
                      _ReminderRow(r: r, overdue: true, onDone: () => _complete(r)),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Text('Bugünün hatırlatmaları', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  if (data.today.isEmpty)
                    AppCard(child: Text('Bugün için planlanmış hatırlatma yok.', style: TextStyle(color: c.textSecondary)))
                  else
                    for (final r in data.today) ...[
                      _ReminderRow(r: r, overdue: false, onDone: () => _complete(r)),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Aktif süreçler', style: Theme.of(context).textTheme.titleMedium),
                      AppButton(title: 'Tümü', variant: AppButtonVariant.ghost, onPressed: () => context.go('/surecler')),
                    ],
                  ),
                  if (data.processes.isEmpty)
                    AppCard(
                      child: Text('Aktif süreç yok. Süreçler sekmesinden adım adım bir iş tanımlayabilirsin.',
                          style: TextStyle(color: c.textSecondary)),
                    )
                  else
                    for (final p in data.processes) ...[
                      AppCard(
                        onTap: () => context.push('/surec/${p.id}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w600))),
                                AppChip(
                                  text: '${p.doneSteps}/${p.totalSteps}',
                                  tone: p.totalSteps > 0 && p.doneSteps == p.totalSteps ? 'success' : 'primary',
                                ),
                              ],
                            ),
                            AppProgressBar(value: p.totalSteps == 0 ? 0 : p.doneSteps / p.totalSteps),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Son notlar', style: Theme.of(context).textTheme.titleMedium),
                      AppButton(title: 'Tümü', variant: AppButtonVariant.ghost, onPressed: () => context.go('/notlar')),
                    ],
                  ),
                  if (data.notes.isEmpty)
                    AppCard(child: Text('Henüz not yok.', style: TextStyle(color: c.textSecondary)))
                  else
                    for (final n in data.notes) ...[
                      AppCard(
                        onTap: () => context.push('/not/${n.id}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(n.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                            if (n.content.isNotEmpty)
                              Text(n.content, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: c.textSecondary, fontSize: 13)),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final int value;
  final String label;
  final Color color;
  const _StatCard({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Expanded(
      child: AppCard(
        child: Column(
          children: [
            Text('$value', style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w700)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, maxLines: 1, style: TextStyle(color: c.textSecondary, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderRow extends StatelessWidget {
  final Reminder r;
  final bool overdue;
  final VoidCallback onDone;
  const _ReminderRow({required this.r, required this.overdue, required this.onDone});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final d = DateTime.parse(r.dueAt);
    return AppCard(
      onTap: () => context.push('/hatirlatma/${r.id}'),
      child: Row(
        children: [
          IconButton(
            icon: Icon(r.done ? Icons.check_circle : Icons.circle_outlined, color: r.done ? c.success : c.textSecondary),
            onPressed: onDone,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.title,
                  style: TextStyle(fontWeight: FontWeight.w600, decoration: r.done ? TextDecoration.lineThrough : null),
                ),
                Text(
                  '${overdue ? formatRelative(r.dueAt) : formatTime(d)}${r.body.isNotEmpty ? ' · ${r.body}' : ''}',
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
          if (overdue) Icon(Icons.error, color: c.danger, size: 20),
        ],
      ),
    );
  }
}
