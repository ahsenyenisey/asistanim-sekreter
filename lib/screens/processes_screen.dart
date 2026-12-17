import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../db/app_database.dart';
import '../db/models.dart';
import '../db/processes_repository.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';

class ProcessesScreen extends StatefulWidget {
  const ProcessesScreen({super.key});

  @override
  State<ProcessesScreen> createState() => _ProcessesScreenState();
}

class _ProcessesScreenState extends State<ProcessesScreen> {
  ProcessStatus? _filter = ProcessStatus.active;
  late Future<List<ProcessItem>> _future;

  ProcessesRepository get _repo => ProcessesRepository(AppDatabase.instance);

  @override
  void initState() {
    super.initState();
    _future = _repo.listProcesses(status: _filter);
  }

  Future<void> _reload() async {
    final next = _repo.listProcesses(status: _filter);
    // Ok fonksiyon atanan Future'ı döndürür; setState bunu hata sayıp
    // yeniden çizimi iptal eder. Bu yüzden blok gövde kullanılır.
    setState(() {
      _future = next;
    });
    await next;
  }

  Future<void> _delete(ProcessItem p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Süreci sil'),
        content: Text('"${p.title}" ve tüm adımları silinsin mi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok == true) {
      await _repo.deleteProcess(p.id);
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
                children: [
                  _FilterButton(label: 'Aktif', active: _filter == ProcessStatus.active, onTap: () {
                    setState(() => _filter = ProcessStatus.active);
                    _reload();
                  }),
                  const SizedBox(width: AppSpacing.sm),
                  _FilterButton(label: 'Biten', active: _filter == ProcessStatus.done, onTap: () {
                    setState(() => _filter = ProcessStatus.done);
                    _reload();
                  }),
                  const SizedBox(width: AppSpacing.sm),
                  _FilterButton(label: 'Arşiv', active: _filter == ProcessStatus.archived, onTap: () {
                    setState(() => _filter = ProcessStatus.archived);
                    _reload();
                  }),
                  const SizedBox(width: AppSpacing.sm),
                  _FilterButton(label: 'Tümü', active: _filter == null, onTap: () {
                    setState(() => _filter = null);
                    _reload();
                  }),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<ProcessItem>>(
                future: _future,
                builder: (context, snap) {
                  final processes = snap.data ?? const <ProcessItem>[];
                  if (snap.connectionState == ConnectionState.done && processes.isEmpty) {
                    return const EmptyState(
                      icon: Icons.account_tree_outlined,
                      title: 'Süreç yok',
                      hint: 'Çok adımlı bir işi (ör. vize başvurusu) adım adım takip et.',
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, 100),
                    itemCount: processes.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, i) {
                      final p = processes[i];
                      return AppCard(
                        onTap: () async {
                          await context.push('/surec/${p.id}');
                          await _reload();
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(p.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                                      if (p.description.isNotEmpty)
                                        Text(p.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: c.textSecondary, fontSize: 13)),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          AppChip(
                                            text: p.status == ProcessStatus.active ? 'Aktif' : (p.status == ProcessStatus.done ? 'Tamamlandı' : 'Arşiv'),
                                            tone: p.status == ProcessStatus.active ? 'primary' : (p.status == ProcessStatus.done ? 'success' : 'neutral'),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text('${p.doneSteps}/${p.totalSteps} adım · ${formatRelative(p.updatedAt)}',
                                                style: TextStyle(color: c.textSecondary, fontSize: 12)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(icon: Icon(Icons.delete_outline, color: c.danger), onPressed: () => _delete(p)),
                              ],
                            ),
                            AppProgressBar(value: p.totalSteps == 0 ? 0 : p.doneSteps / p.totalSteps),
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
          await context.push('/surec/yeni');
          await _reload();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _FilterButton({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppButton(
      title: label,
      variant: active ? AppButtonVariant.primary : AppButtonVariant.secondary,
      onPressed: onTap,
    );
  }
}
