import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../db/app_database.dart';
import '../db/settings_repository.dart';
import '../services/ai_service.dart';
import '../services/backup_service.dart';
import '../services/notification_service.dart';
import '../services/secure_store_service.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameCtrl = TextEditingController();
  final _apiKeyCtrl = TextEditingController();
  String _model = defaultModel;
  bool _voice = false;
  bool _busy = false;
  String _appVersion = '';

  SettingsRepository get _settings => SettingsRepository(AppDatabase.instance);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final name = await _settings.get(SettingKeys.userName) ?? '';
    final key = await SecureStoreService.instance.getApiKey() ?? '';
    final model = await _settings.get(SettingKeys.model) ?? defaultModel;
    final voice = await _settings.get(SettingKeys.voiceReplies) == '1';
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _nameCtrl.text = name;
      _apiKeyCtrl.text = key;
      _model = model;
      _voice = voice;
      _appVersion = info.version;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _apiKeyCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    await _settings.set(SettingKeys.userName, _nameCtrl.text.trim());
    await SecureStoreService.instance.setApiKey(_apiKeyCtrl.text.trim());
    await _settings.set(SettingKeys.model, _model);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ayarlar güncellendi.')));
  }

  Future<void> _toggleVoice(bool v) async {
    setState(() => _voice = v);
    await _settings.set(SettingKeys.voiceReplies, v ? '1' : '0');
    if (v) SpeechService.instance.speak('Sesli yanıtlar açıldı.');
  }

  Future<void> _doExport() async {
    setState(() => _busy = true);
    try {
      await exportBackup(AppDatabase.instance);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Dışa aktarma başarısız: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _doImport() async {
    setState(() => _busy = true);
    try {
      final payload = await pickAndReadBackup();
      if (payload == null) return;
      final r = await importBackup(AppDatabase.instance, payload);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${r.notes} not, ${r.reminders} hatırlatma, ${r.processes} süreç eklendi.')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('İçe aktarma başarısız: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _testPermission() async {
    final ok = await NotificationService.instance.ensurePermission();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Bildirim izni verildi ✅' : 'Bildirim izni verilmedi ❌')));
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Profil', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.md),
                  TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Adın', hintText: 'Asistan sana nasıl hitap etsin?')),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Yapay zekâ (Claude)', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    "Anahtar yalnızca bu cihazda, güvenli depoda (Keychain/Keystore) saklanır. Anahtar yoksa asistan çevrimdışı kural tabanlı modda çalışır.",
                    style: TextStyle(color: c.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _apiKeyCtrl,
                    obscureText: true,
                    autocorrect: false,
                    decoration: const InputDecoration(labelText: 'Anthropic API anahtarı', hintText: 'sk-ant-...'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Model', style: TextStyle(color: c.textSecondary, fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  for (final m in modelOptions) ...[
                    AppButton(
                      title: m.label,
                      variant: _model == m.id ? AppButtonVariant.primary : AppButtonVariant.secondary,
                      alignment: MainAxisAlignment.start,
                      onPressed: () => setState(() => _model = m.id),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Yanıtları sesli oku'),
                      Switch(value: _voice, onChanged: _toggleVoice),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(title: 'Kaydet', icon: Icons.check, onPressed: _saveProfile),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bildirimler', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(title: 'Bildirim iznini kontrol et', icon: Icons.notifications_outlined, variant: AppButtonVariant.secondary, onPressed: _testPermission),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Yedekleme', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Tüm notlar, hatırlatmalar ve süreçler JSON olarak dışa aktarılır; başka bir cihazda geri yüklenebilir.',
                    style: TextStyle(color: c.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(child: AppButton(title: 'Dışa aktar', icon: Icons.ios_share, variant: AppButtonVariant.secondary, loading: _busy, onPressed: _doExport)),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: AppButton(title: 'İçe aktar', icon: Icons.download_outlined, variant: AppButtonVariant.secondary, loading: _busy, onPressed: _doImport)),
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
                  Text('Hakkında', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Asistanım v$_appVersion · Mobil Programlama dersi projesi (İÜC, 2026).', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                  Text('Veriler cihazda SQLite ile saklanır. Bildirimler yerel olarak zamanlanır.', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
