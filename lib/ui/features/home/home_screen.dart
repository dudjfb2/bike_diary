import 'package:flutter/material.dart';
import '../home/home_dashboard.dart';
import '../profile/profile_screen.dart';

/// Main scaffold with bottom [NavigationBar] mirroring the mockup's
/// 4-tab layout: Головна · Поїздки · Сервіс · Профіль.
///
/// Tabs 1 (Поїздки) and 2 (Сервіс) are placeholder screens — they will be
/// implemented in future lab work.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<_NavItem> _items = [
    _NavItem(icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Головна'),
    _NavItem(icon: Icons.directions_bike_outlined, selectedIcon: Icons.directions_bike, label: 'Поїздки'),
    _NavItem(icon: Icons.build_outlined, selectedIcon: Icons.build, label: 'Сервіс'),
    _NavItem(icon: Icons.person_outlined, selectedIcon: Icons.person, label: 'Профіль'),
  ];

  Widget get _body {
    switch (_selectedIndex) {
      case 0:
        return const HomeDashboard();
      case 3:
        return const ProfileScreen();
      default:
        return _PlaceholderTab(label: _items[_selectedIndex].label);
    }
  }

  String get _title {
    if (_selectedIndex == 0) return 'Щоденник велосипедиста';
    return _items[_selectedIndex].label;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: _body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: _items
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

/// Simple placeholder for tabs not yet implemented.
class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$label\n(буде реалізовано)',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

