import 'package:flutter/material.dart';

import 'core/app_controller.dart';
import 'core/theme.dart';
import 'screens/app_library/app_library_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/environments/environments_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/tools/tools_screen.dart';
import 'widgets/kui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KDualApp());
}

class KDualApp extends StatefulWidget {
  const KDualApp({super.key});

  @override
  State<KDualApp> createState() => _KDualAppState();
}

class _KDualAppState extends State<KDualApp> {
  final AppController controller = AppController();

  @override
  void initState() {
    super.initState();
    controller.load();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'K-Dual Space',
          debugShowCheckedModeBanner: false,
          theme: KTheme.light(),
          darkTheme: KTheme.dark(),
          themeMode: controller.themeMode,
          home: HomeShell(controller: controller),
        );
      },
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final pages = <Widget>[
      DashboardScreen(controller: c, onOpenEnvironments: () => setState(() => index = 1)),
      EnvironmentsScreen(controller: c),
      AppLibraryScreen(controller: c),
      ToolsScreen(controller: c),
      SettingsScreen(controller: c),
    ];
    return KBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(child: IndexedStack(index: index, children: pages)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => setState(() => index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.layers_outlined), selectedIcon: Icon(Icons.layers), label: 'Environments'),
            NavigationDestination(icon: Icon(Icons.apps_outlined), selectedIcon: Icon(Icons.apps), label: 'Apps'),
            NavigationDestination(icon: Icon(Icons.build_outlined), selectedIcon: Icon(Icons.build), label: 'Tools'),
            NavigationDestination(icon: Icon(Icons.more_horiz), selectedIcon: Icon(Icons.more_horiz), label: 'More'),
          ],
        ),
      ),
    );
  }
}
