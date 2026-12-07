import 'package:asistanim/services/notification_service.dart';

/// Testlerde gerçek bildirim eklentisi yerine kullanılan sahte servis.
/// Çağrıları kaydeder; platform kanalına hiç dokunmaz.
class FakeNotificationService implements NotificationService {
  bool permissionGranted = true;
  String nextId = 'fake-1';

  int permissionRequests = 0;
  final cancelled = <String?>[];
  final scheduled = <({String title, String body, DateTime dueAt})>[];

  @override
  Future<void> configure() async {}

  @override
  Future<bool> ensurePermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  /// Gerçek servis gibi geçmiş zaman ya da izin yoksa `null` döner.
  @override
  Future<String?> scheduleReminder(String title, String body, DateTime dueAt) async {
    scheduled.add((title: title, body: body, dueAt: dueAt));
    if (!dueAt.isAfter(DateTime.now()) || !permissionGranted) return null;
    return nextId;
  }

  @override
  Future<void> cancel(String? notificationId) async {
    cancelled.add(notificationId);
  }
}
