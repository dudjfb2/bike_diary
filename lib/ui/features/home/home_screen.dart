import 'package:flutter/material.dart';
import '../home/home_dashboard.dart';
import '../profile/profile_screen.dart';
import '../rides/rides_screen.dart';
import '../service/service_screen.dart';

/// Головний каркас застосунку з нижньою панеллю навігації [NavigationBar].
/// Відповідає 4-вкладковому макету ЛР №2: Головна · Поїздки · Сервіс · Профіль.
/// Задовольняє вимоги ЛР №5 (п. 1.1).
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

  void _onNavigateToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget get _body {
    switch (_selectedIndex) {
      case 0:
        return HomeDashboard(onNavigateToService: () => _onNavigateToTab(2));
      case 1:
        return const RidesScreen();
      case 2:
        return const ServiceScreen();
      case 3:
        return const ProfileScreen();
      default:
        return const HomeDashboard();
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
        onDestinationSelected: _onNavigateToTab,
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
