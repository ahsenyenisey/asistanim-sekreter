import 'package:asistanim/db/app_database.dart';
import 'package:asistanim/db/reminders_repository.dart';
import 'package:asistanim/screens/reminder_editor_screen.dart';
import 'package:asistanim/utils/date_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers/fake_notification_service.dart';
import 'helpers/reminder_test_utils.dart';

const _pastWarning = 'Seçilen zaman geçmişte. Kayıt yapılır ama bildirim planlanmaz.';

void main() {
  late FakeNotificationService notifications;

  RemindersRepository repo() => RemindersRepository(AppDatabase.instance);

  /// Editör kaydedince `context.pop()` çağırdığı için gerçek bir GoRouter
  /// içinde, liste sayfasının üstüne itilerek açılır.
  Future<void> openEditor(WidgetTester tester, String id) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const Scaffold(body: Text('liste'))),
        GoRoute(
          path: '/hatirlatma/:id',
          builder: (context, state) => ReminderEditorScreen(id: state.pathParameters['id']!, notifications: notifications),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(theme: testTheme, routerConfig: router));
    router.push('/hatirlatma/$id');
    await settleUi(tester);
  }

  /// Saat metni dakika sınırına denk gelebileceği için iki olası değeri kabul eder.
  Matcher timeAround(DateTime Function() expected) {
    final a = formatTime(expected());
    final b = formatTime(expected().add(const Duration(minutes: 1)));
    return anyOf(a, b);
  }

  String timeButtonText(WidgetTester tester) {
    final buttons = tester.widgetList<OutlinedButton>(find.byType(OutlinedButton)).toList();
    return (buttons[1].child as Text).data!;
  }

  String dateButtonText(WidgetTester tester) {
    final buttons = tester.widgetList<OutlinedButton>(find.byType(OutlinedButton)).toList();
    return (buttons[0].child as Text).data!;
  }

  setUp(() => notifications = FakeNotificationService());

  testWidgets('hızlı butonlar zamanı +1 saat, +3 saat ve yarın 09:00 yapar', (tester) async {
    await openTestDatabase(tester);
    await openEditor(tester, 'yeni');

    final start = DateTime.now();
    await tester.tap(find.text('+3 saat'));
    await tester.pump();
    expect(timeButtonText(tester), timeAround(() => start.add(const Duration(hours: 3))));
    expect(dateButtonText(tester), formatDate(start.add(const Duration(hours: 3))));

    await tester.tap(find.text('+1 saat'));
    await tester.pump();
    expect(timeButtonText(tester), timeAround(() => start.add(const Duration(hours: 1))));

    await tester.tap(find.text('Yarın 09:00'));
    await tester.pump();
    expect(timeButtonText(tester), '09:00');
    expect(dateButtonText(tester), formatDate(start.add(const Duration(days: 1))));
    expect(find.text(_pastWarning), findsNothing);
  });

  testWidgets('zamanı geçmiş hatırlatmada uyarı gösterilir, gelecek zamanda gösterilmez', (tester) async {
    await openTestDatabase(tester);
    final id = await tester.runAsync(
      () => repo().createReminder(title: 'Eski', dueAt: DateTime.now().subtract(const Duration(days: 1)).toIso8601String()),
    );
    await openEditor(tester, '$id');
    expect(find.text('Eski'), findsOneWidget);
    expect(find.text(_pastWarning), findsOneWidget);

    await tester.tap(find.text('+1 saat'));
    await tester.pump();
    expect(find.text(_pastWarning), findsNothing);
  });

  testWidgets('kaydet: izin ister, bildirimi zamanlar ve kimliğini veritabanına yazar', (tester) async {
    await openTestDatabase(tester);
    notifications.nextId = 'bildirim-7';
    await openEditor(tester, 'yeni');

    await tester.enterText(find.widgetWithText(TextField, 'Başlık'), '  Dişçi  ');
    await tester.enterText(find.widgetWithText(TextField, 'Açıklama (isteğe bağlı)'), 'Kadıköy');
    await tester.tap(find.text('+3 saat'));
    await tester.pump();
    await tester.tap(find.text('Kaydet'));
    await settleUi(tester);

    expect(notifications.permissionRequests, greaterThanOrEqualTo(1));
    expect(notifications.scheduled, hasLength(1));
    expect(notifications.scheduled.single.title, 'Dişçi');
    expect(notifications.scheduled.single.body, 'Kadıköy');
    expect(notifications.scheduled.single.dueAt.isAfter(DateTime.now().add(const Duration(hours: 2))), isTrue);

    final saved = await tester.runAsync(() => repo().listReminders());
    expect(saved, hasLength(1));
    expect(saved!.single.title, 'Dişçi');
    expect(saved.single.notificationId, 'bildirim-7');
    expect(find.text('liste'), findsOneWidget, reason: 'kaydedince editör kapanır');
  });

  testWidgets('düzenlemede eski bildirim iptal edilir, yenisi zamanlanır', (tester) async {
    await openTestDatabase(tester);
    final id = await tester.runAsync(
      () => repo().createReminder(title: 'Toplantı', dueAt: DateTime.now().add(const Duration(days: 1)).toIso8601String(), notificationId: 'eski-1'),
    );
    notifications.nextId = 'yeni-2';
    await openEditor(tester, '$id');

    await tester.tap(find.text('+1 saat'));
    await tester.pump();
    await tester.tap(find.text('Kaydet'));
    await settleUi(tester);

    expect(notifications.cancelled, ['eski-1']);
    expect(notifications.scheduled, hasLength(1));
    final saved = await tester.runAsync(() => repo().getReminder(id!));
    expect(saved!.notificationId, 'yeni-2');
  });

  testWidgets('geçmiş zamanla kaydedilince hatırlatma kaydedilir ama bildirim kimliği boş kalır', (tester) async {
    await openTestDatabase(tester);
    final id = await tester.runAsync(
      () => repo().createReminder(title: 'Kaçırılan', dueAt: DateTime.now().subtract(const Duration(hours: 3)).toIso8601String()),
    );
    await openEditor(tester, '$id');

    await tester.tap(find.text('Kaydet'));
    await settleUi(tester);

    final saved = await tester.runAsync(() => repo().getReminder(id!));
    expect(saved!.title, 'Kaçırılan');
    expect(saved.notificationId, isNull);
  });
}
