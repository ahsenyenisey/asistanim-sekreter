import 'package:asistanim/db/app_database.dart';
import 'package:asistanim/db/reminders_repository.dart';
import 'package:asistanim/screens/reminders_screen.dart';
import 'package:asistanim/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_notification_service.dart';
import 'helpers/reminder_test_utils.dart';

void main() {
  late FakeNotificationService notifications;

  RemindersRepository repo() => RemindersRepository(AppDatabase.instance);

  Future<int> addReminder(WidgetTester tester, String title, DateTime due, {bool done = false, String? notificationId}) async {
    final id = await tester.runAsync(
      () => repo().createReminder(title: title, dueAt: due.toIso8601String(), notificationId: notificationId),
    );
    if (done) await tester.runAsync(() => repo().setDone(id!, true));
    return id!;
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(theme: testTheme, home: RemindersScreen(notifications: notifications)));
    await settleDb(tester);
  }

  double top(WidgetTester tester, String text) => tester.getTopLeft(find.text(text)).dy;

  setUp(() => notifications = FakeNotificationService());

  testWidgets('bekleyenler yakın tarihten uzağa sıralanır, tamamlananlar gizlidir', (tester) async {
    await openTestDatabase(tester);
    final now = DateTime.now();
    await addReminder(tester, 'Sonra', now.add(const Duration(days: 3)));
    await addReminder(tester, 'Önce', now.add(const Duration(hours: 2)));
    await addReminder(tester, 'Bitti', now.add(const Duration(hours: 1)), done: true);

    await pumpScreen(tester);

    expect(find.text('2 bekleyen'), findsOneWidget);
    expect(find.text('Bitti'), findsNothing);
    expect(top(tester, 'Önce'), lessThan(top(tester, 'Sonra')));
  });

  testWidgets('tamamlananları göster/gizle filtresi', (tester) async {
    await openTestDatabase(tester);
    final now = DateTime.now();
    await addReminder(tester, 'Bekleyen', now.add(const Duration(days: 1)));
    await addReminder(tester, 'Bitti', now.add(const Duration(hours: 1)), done: true);
    await pumpScreen(tester);
    expect(find.text('Bitti'), findsNothing);

    await tester.tap(find.text('Tamamlananları göster'));
    await settleDb(tester);
    expect(find.text('Bitti'), findsOneWidget);
    expect(find.text('Tamamlananları gizle'), findsOneWidget);
    // Tamamlanan, tarihi daha yakın olsa da bekleyenin altında kalır.
    expect(top(tester, 'Bekleyen'), lessThan(top(tester, 'Bitti')));

    await tester.tap(find.text('Tamamlananları gizle'));
    await settleDb(tester);
    expect(find.text('Bitti'), findsNothing);
  });

  testWidgets('zamanı geçmiş bekleyen hatırlatma kırmızı (danger) rozetle gösterilir', (tester) async {
    await openTestDatabase(tester);
    final now = DateTime.now();
    await addReminder(tester, 'Gecikmiş', now.subtract(const Duration(hours: 2)), notificationId: 'n1');
    await addReminder(tester, 'Zamanında', now.add(const Duration(days: 2)), notificationId: 'n2');
    await pumpScreen(tester);

    AppChip chipOf(String title) => tester.widget<AppChip>(
          find.descendant(of: find.ancestor(of: find.text(title), matching: find.byType(AppCard)), matching: find.byType(AppChip)).first,
        );

    expect(chipOf('Gecikmiş').tone, 'danger');
    expect(chipOf('Zamanında').tone, 'primary');
  });

  testWidgets('tamamlandı işaretlenince zamanlanmış bildirim iptal edilir', (tester) async {
    await openTestDatabase(tester);
    final id = await addReminder(tester, 'Dişçi', DateTime.now().add(const Duration(hours: 5)), notificationId: '42');
    await pumpScreen(tester);

    await tester.tap(find.byIcon(Icons.circle_outlined));
    await settleDb(tester);

    expect(notifications.cancelled, ['42']);
    final saved = await tester.runAsync(() => repo().getReminder(id));
    expect(saved!.done, isTrue);
    expect(find.text('Dişçi'), findsNothing);
    expect(find.text('0 bekleyen'), findsOneWidget);
  });
}
