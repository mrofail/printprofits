import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/settings_provider.dart';
import 'theme/app_theme.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/calculator/calculator_screen.dart';
import 'screens/history/history_screen.dart';
import 'screens/inventory/filaments_screen.dart';
import 'screens/inventory/printers_screen.dart';
import 'screens/inventory/add_filament_screen.dart';
import 'screens/inventory/add_printer_screen.dart';
import 'screens/settings/settings_screen.dart';

class PrintProfitApp extends ConsumerWidget {
  const PrintProfitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    ThemeMode themeMode;
    switch (settings.themeMode) {
      case 'light':
        themeMode = ThemeMode.light;
        break;
      case 'dark':
        themeMode = ThemeMode.dark;
        break;
      default:
        themeMode = ThemeMode.system;
    }

    return MaterialApp(
      title: 'PrintProfit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routes: {
        '/': (ctx) => settings.onboardingComplete
            ? const MainShell()
            : const OnboardingScreen(),
        // Always the main app. Onboarding navigates here on completion so it
        // doesn't depend on the '/' closure re-resolving onboardingComplete
        // (which caused the user to be bounced back through onboarding).
        '/home': (ctx) => const MainShell(),
        '/add-printer': (ctx) => const AddPrinterScreen(),
        '/add-filament': (ctx) => const AddFilamentScreen(),
        '/settings': (ctx) => const SettingsScreen(),
      },
      onGenerateRoute: (settings_) {
        if (settings_.name == '/edit-printer') {
          final args = settings_.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (_) => AddPrinterScreen(
              editing: args['printer'],
              editIndex: args['index'],
            ),
          );
        }
        if (settings_.name == '/edit-filament') {
          final args = settings_.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (_) => AddFilamentScreen(
              editing: args['filament'],
              editIndex: args['index'],
            ),
          );
        }
        return null;
      },
    );
  }
}

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _currentIndex = 0;

  static const _tabs = [
    CalculatorScreen(),
    HistoryScreen(),
    _InventoryShell(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calculate_outlined), activeIcon: Icon(Icons.calculate), label: 'Calculator'),
          BottomNavigationBarItem(icon: Icon(Icons.history_outlined), activeIcon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), activeIcon: Icon(Icons.inventory_2), label: 'Inventory'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
      floatingActionButton: _currentIndex == 2 ? _InventoryFab(key: const ValueKey('inv-fab')) : null,
    );
  }
}

class _InventoryShell extends StatefulWidget {
  const _InventoryShell();

  @override
  State<_InventoryShell> createState() => _InventoryShellState();
}

class _InventoryShellState extends State<_InventoryShell>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.colorize), text: 'Filaments'),
            Tab(icon: Icon(Icons.print), text: 'Printers'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          FilamentsScreen(),
          PrintersScreen(),
        ],
      ),
    );
  }
}

class _InventoryFab extends StatelessWidget {
  const _InventoryFab({super.key});

  @override
  Widget build(BuildContext context) {
    // Determine which tab is active via DefaultTabController lookup
    // We show context-aware FAB
    return FloatingActionButton(
      onPressed: () => Navigator.pushNamed(context, '/add-filament'),
      backgroundColor: const Color(0xFF00AE42),
      child: const Icon(Icons.add, color: Colors.white),
    );
  }
}
