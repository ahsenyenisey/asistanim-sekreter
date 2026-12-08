import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'db/app_database.dart';
import 'screens/assistant_screen.dart';
import 'screens/note_editor_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/process_detail_screen.dart';
import 'screens/processes_screen.dart';
import 'screens/reminder_editor_screen.dart';
import 'screens/reminders_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/today_screen.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';
import 'widgets/root_tabs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.open();
  await NotificationService.instance.configure();
  runApp(const AsistanimApp());
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  errorBuilder: (context, state) => const _MissingRouteScreen(),
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => RootTabs(location: state.uri.toString(), child: child),
      routes: [
        GoRoute(path: '/', builder: (context, state) => const TodayScreen()),
        GoRoute(path: '/notlar', builder: (context, state) => const NotesScreen()),
        GoRoute(path: '/hatirlatmalar', builder: (context, state) => const RemindersScreen()),
        GoRoute(path: '/surecler', builder: (context, state) => const ProcessesScreen()),
        GoRoute(path: '/asistan', builder: (context, state) => const AssistantScreen()),
      ],
    ),
    GoRoute(
      path: '/not/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => NoteEditorScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/hatirlatma/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => ReminderEditorScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/surec/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => ProcessDetailScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/ayarlar',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);

class AsistanimApp extends StatelessWidget {
  const AsistanimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Asistanım',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(AppColors.light, Brightness.light),
      darkTheme: buildAppTheme(AppColors.dark, Brightness.dark),
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}

/// Tanımlı olmayan bir adrese gidildiğinde gösterilir.
class _MissingRouteScreen extends StatelessWidget {
  const _MissingRouteScreen();

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Asistanım')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.construction_outlined, size: 44, color: c.textSecondary),
              const SizedBox(height: AppSpacing.sm),
              Text('Sayfa bulunamadı.', style: TextStyle(color: c.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
