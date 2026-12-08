import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const _tabs = [
  (path: '/', label: 'Bugün', icon: Icons.today_outlined, activeIcon: Icons.today),
  (path: '/notlar', label: 'Notlar', icon: Icons.description_outlined, activeIcon: Icons.description),
  (path: '/hatirlatmalar', label: 'Hatırlatmalar', icon: Icons.alarm_outlined, activeIcon: Icons.alarm),
  (path: '/surecler', label: 'Süreçler', icon: Icons.account_tree_outlined, activeIcon: Icons.account_tree),
  (path: '/asistan', label: 'Asistan', icon: Icons.auto_awesome_outlined, activeIcon: Icons.auto_awesome),
];

/// Alt sekme çubuğunu barındıran kabuk.
class RootTabs extends StatelessWidget {
  final String location;
  final Widget child;
  const RootTabs({super.key, required this.location, required this.child});

  int get _currentIndex {
    final i = _tabs.indexWhere((t) => t.path == location);
    return i == -1 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => context.go(_tabs[i].path),
        items: [
          for (final t in _tabs)
            BottomNavigationBarItem(icon: Icon(t.icon), activeIcon: Icon(t.activeIcon), label: t.label),
        ],
      ),
    );
  }
}
