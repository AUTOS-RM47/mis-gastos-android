import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'data/app_repository.dart';
import 'screens/categories_screen.dart';
import 'screens/movements_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/summaries_screen.dart';
import 'state/finance_controller.dart';
import 'widgets/transaction_sheet.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = kIsWeb
      ? InMemoryAppRepository(preloadSamples: false)
      : SqliteAppRepository();
  runApp(MisGastosApp(repository: repo));
}

class MisGastosApp extends StatefulWidget {
  const MisGastosApp({
    super.key,
    required this.repository,
    this.initialMonth,
  });

  final AppRepository repository;
  final DateTime? initialMonth;

  @override
  State<MisGastosApp> createState() => _MisGastosAppState();
}

class _MisGastosAppState extends State<MisGastosApp> {
  late final FinanceController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FinanceController(
      widget.repository,
      initialMonth: widget.initialMonth,
    );
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  ThemeMode _resolveThemeMode(String pref) {
    return switch (pref) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        const seedColor = Color(0xFF006D5B);
        return MaterialApp(
          title: 'Mis Gastos',
          debugShowCheckedModeBanner: false,
          themeMode: _resolveThemeMode(_controller.settings.themePreference),
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: seedColor,
              brightness: Brightness.light,
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: seedColor,
              brightness: Brightness.dark,
            ),
          ),
          home: HomeShell(controller: _controller),
        );
      },
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final FinanceController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    if (ctrl.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final screens = [
      MovementsScreen(controller: ctrl),
      SummariesScreen(controller: ctrl),
      CategoriesScreen(controller: ctrl),
      SettingsScreen(controller: ctrl),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      floatingActionButton: _selectedIndex < 2
          ? FloatingActionButton.extended(
              onPressed: () =>
                  showTransactionSheet(context: context, controller: ctrl),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Movimientos',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Resúmenes',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category),
            label: 'Categorías',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}
