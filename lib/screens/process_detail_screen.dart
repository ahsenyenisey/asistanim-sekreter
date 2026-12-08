import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../db/app_database.dart';
import '../db/models.dart';
import '../db/processes_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ProcessDetailScreen extends StatefulWidget {
  final String id;
  const ProcessDetailScreen({super.key, required this.id});

  @override
  State<ProcessDetailScreen> createState() => _ProcessDetailScreenState();
}

class _ProcessDetailScreenState extends State<ProcessDetailScreen> {
  late final bool _isNew = widget.id == 'yeni';
  int? _processId;

  ProcessesRepository get _repo => ProcessesRepository(AppDatabase.instance);

  ProcessItem? _process;
  List<ProcessStep> _steps = [];
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _draftStepsCtrl = TextEditingController();
  final _newStepCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _processId = _isNew ? null : int.parse(widget.id);
    if (_processId != null) _load();
  }

  Future<void> _load() async {
    if (_processId == null) return;
    final p = await _repo.getProcess(_processId!);
    final s = await _repo.listSteps(_processId!);
    if (!mounted) return;
    setState(() {
      _process = p;
      _steps = s;
      if (p != null) {
        _titleCtrl.text = p.title;
        _descCtrl.text = p.description;
      }
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _draftStepsCtrl.dispose();
    _newStepCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Süreç için bir başlık yaz.')));
      return;
    }
    setState(() => _saving = true);
    try {
      final steps = _draftStepsCtrl.text.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      final newId = await _repo.createProcess(title: _titleCtrl.text.trim(), description: _descCtrl.text.trim(), steps: steps);
      if (!mounted) return;
      setState(() => _processId = newId);
      context.replace('/surec/$newId');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveMeta() async {
    if (_processId == null) return;
    await _repo.updateProcess(_processId!, title: _titleCtrl.text.trim().isNotEmpty ? _titleCtrl.text.trim() : 'Adsız süreç', description: _descCtrl.text.trim());
    await _load();
  }

  Future<void> _toggleStep(ProcessStep s) async {
    if (_processId == null) return;
    await _repo.setStepDone(s.id, !s.done);
    final fresh = await _repo.listSteps(_processId!);
    final allDone = fresh.isNotEmpty && fresh.every((x) => x.done);
    if (allDone && _process?.status == ProcessStatus.active) {
      await _repo.setStatus(_processId!, ProcessStatus.done);
    } else if (!allDone && _process?.status == ProcessStatus.done) {
      await _repo.setStatus(_processId!, ProcessStatus.active);
    }
    await _load();
  }

  Future<void> _addStep() async {
    if (_processId == null || _newStepCtrl.text.trim().isEmpty) return;
    await _repo.addStep(_processId!, _newStepCtrl.text.trim());
    _newStepCtrl.clear();
    await _load();
  }

  Future<void> _delete() async {
    if (_processId == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Süreci sil'),
        content: const Text('Süreç ve adımları silinecek.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok == true) {
      await _repo.deleteProcess(_processId!);
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final done = _steps.where((s) => s.done).length;
    return Scaffold(
      appBar: AppBar(
        title: Text(_processId == null ? 'Yeni Süreç' : 'Süreç'),
        actions: [if (_processId != null) IconButton(icon: Icon(Icons.delete_outline, color: c.danger), onPressed: _delete)],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            TextField(
              controller: _titleCtrl,
              autofocus: _isNew,
              decoration: const InputDecoration(labelText: 'Başlık', hintText: 'Ör. Vize başvurusu'),
              onEditingComplete: _saveMeta,
              onTapOutside: (_) => _saveMeta(),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _descCtrl,
              maxLines: 4,
              minLines: 3,
              decoration: const InputDecoration(labelText: 'Açıklama', hintText: 'Sürecin amacı, notlar...', alignLabelWithHint: true),
              onEditingComplete: _saveMeta,
              onTapOutside: (_) => _saveMeta(),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_processId == null) ...[
              TextField(
                controller: _draftStepsCtrl,
                maxLines: 6,
                minLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Adımlar (her satıra bir adım)',
                  hintText: 'Pasaport fotokopisi\nFormu doldur\nRandevu al',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(title: 'Süreci oluştur', icon: Icons.add, loading: _saving, onPressed: _create),
            ] else ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Adımlar', style: Theme.of(context).textTheme.titleMedium),
                        AppChip(text: '$done/${_steps.length}', tone: _steps.isNotEmpty && done == _steps.length ? 'success' : 'primary'),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (_steps.isEmpty) Text('Henüz adım yok.', style: TextStyle(color: c.textSecondary)),
                    for (final s in _steps)
                      CheckRow(
                        checked: s.done,
                        label: s.title,
                        onToggle: () => _toggleStep(s),
                        onDelete: () async {
                          await _repo.deleteStep(s.id);
                          await _load();
                        },
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _newStepCtrl,
                            decoration: const InputDecoration(hintText: 'Yeni adım ekle'),
                            onSubmitted: (_) => _addStep(),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        AppButton(title: 'Ekle', icon: Icons.add, onPressed: _addStep),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Durum', style: TextStyle(fontWeight: FontWeight.w600)),
                        AppChip(
                          text: _process?.status == ProcessStatus.active ? 'Aktif' : (_process?.status == ProcessStatus.done ? 'Tamamlandı' : 'Arşiv'),
                          tone: _process?.status == ProcessStatus.active ? 'primary' : (_process?.status == ProcessStatus.done ? 'success' : 'neutral'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            title: 'Aktif',
                            variant: AppButtonVariant.secondary,
                            onPressed: () async {
                              await _repo.setStatus(_processId!, ProcessStatus.active);
                              await _load();
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            title: 'Tamamlandı',
                            variant: AppButtonVariant.secondary,
                            onPressed: () async {
                              await _repo.setStatus(_processId!, ProcessStatus.done);
                              await _load();
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            title: 'Arşivle',
                            variant: AppButtonVariant.secondary,
                            onPressed: () async {
                              await _repo.setStatus(_processId!, ProcessStatus.archived);
                              await _load();
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
