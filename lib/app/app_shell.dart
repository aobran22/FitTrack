import 'package:flutter/material.dart';

import '../entry/new_entry_screen.dart';
import '../history/history_screen.dart';
import '../plan/plan_screen.dart';
import '../statistics/statistics_screen.dart';

/// Glavni okvir aplikacije s donjom navigacijskom trakom.
///
/// [IndexedStack] čuva stanje svakog ekrana (npr. odabrani način prikaza
/// povijesti) dok korisnik prelazi s jednog na drugi.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const _screens = [
    HistoryScreen(),
    NewEntryScreen(),
    PlanScreen(),
    StatisticsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Povijest',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Unos',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_view_week_outlined),
            selectedIcon: Icon(Icons.calendar_view_week),
            label: 'Plan',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Statistika',
          ),
        ],
      ),
    );
  }
}
