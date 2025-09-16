import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'screens/route_selection_screen.dart';
import 'admin/admin_home_screen.dart';

void main() {
  runApp(const BusApp());
}

class BusApp extends StatelessWidget {
  const BusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema de Transporte',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      home: kIsWeb ? const WebHomeScreen() : const RouteSelectionScreen(),
    );
  }
}

class WebHomeScreen extends StatefulWidget {
  const WebHomeScreen({super.key});

  @override
  State<WebHomeScreen> createState() => _WebHomeScreenState();
}

class _WebHomeScreenState extends State<WebHomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    RouteSelectionScreen(),
    AdminHomeScreen(),
  ];

  final List<String> _titles = [
    'Rotas de Ônibus (Passageiro)',
    'Painel do Administrador',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_selectedIndex])),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.directions_bus), label: 'Rotas'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Admin'),
        ],
      ),
    );
  }
}
