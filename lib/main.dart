import 'package:flutter/material.dart';

import 'notification_service.dart';
import 'screens/checklist_screen.dart';
import 'screens/log_screen.dart';
import 'screens/timeline_screen.dart';
import 'screens/tips_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await NotificationService.init();
  } catch (_) {
    // The app still works without notifications.
  }
  runApp(const DengueGuardApp());
}

class DengueGuardApp extends StatelessWidget {
  const DengueGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DengueGuard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFC62828)),
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          LogScreen(onSaved: () => setState(() => _index = 1)),
          const TimelineScreen(),
          const ChecklistScreen(),
          const TipsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.edit_note), label: 'Log'),
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'Timeline'),
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Checklist'),
          NavigationDestination(icon: Icon(Icons.lightbulb_outline), label: 'Tips'),
        ],
      ),
    );
  }
}
