import 'dart:io' show Platform;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Yerel bildirim servisi. Hatırlatmalar cihaz üzerinde zamanlanır;
/// uzak sunucu veya push token gerekmez.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _configured = false;

  Future<void> configure() async {
    if (_configured) return;
    _configured = true;

    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.local);
    } catch (_) {
      // Zaman dilimi tespit edilemezse UTC'ye düşülür; bildirim yine de kurulur.
    }

    try {
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings();
      const macInit = DarwinInitializationSettings();
      await _plugin.initialize(
        const InitializationSettings(android: androidInit, iOS: iosInit, macOS: macInit),
      );

      if (Platform.isAndroid) {
        const channel = AndroidNotificationChannel(
          'reminders',
          'Hatırlatmalar',
          description: 'Asistanım hatırlatma bildirimleri',
          importance: Importance.max,
        );
        await _plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(channel);
      }
    } catch (_) {
      // Platform kanalı yoksa (ör. birim testleri) bildirim sessizce devre dışı kalır.
    }
  }

  Future<bool> ensurePermission() async {
    try {
      if (Platform.isAndroid) {
        final granted = await _plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
        return granted ?? false;
      }
      if (Platform.isIOS) {
        final granted = await _plugin
            .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
        return granted ?? false;
      }
      if (Platform.isMacOS) {
        final granted = await _plugin
            .resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
        return granted ?? false;
      }
      return true;
    } catch (_) {
      // Platform kanalı yoksa (ör. birim testleri) izin sessizce reddedilmiş sayılır.
      return false;
    }
  }

  /// Hatırlatmayı zamanlar ve bildirim kimliğini döner (iptal için saklanır).
  Future<String?> scheduleReminder(String title, String body, DateTime dueAt) async {
    if (!dueAt.isAfter(DateTime.now())) return null;
    final ok = await ensurePermission();
    if (!ok) return null;

    final id = dueAt.millisecondsSinceEpoch.remainder(2147483647);
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body.isNotEmpty ? body : 'Hatırlatma zamanı geldi.',
        tz.TZDateTime.from(dueAt, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails('reminders', 'Hatırlatmalar', importance: Importance.max),
          iOS: DarwinNotificationDetails(),
          macOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      return id.toString();
    } catch (_) {
      // Platform kanalı yoksa (ör. birim testleri) hatırlatma yine de kaydedilir,
      // sadece bildirim planlanamaz.
      return null;
    }
  }

  Future<void> cancel(String? notificationId) async {
    if (notificationId == null) return;
    final id = int.tryParse(notificationId);
    if (id == null) return;
    try {
      await _plugin.cancel(id);
    } catch (_) {
      // Bildirim zaten tetiklenmiş ya da silinmiş olabilir; sessizce geç.
    }
  }
}
