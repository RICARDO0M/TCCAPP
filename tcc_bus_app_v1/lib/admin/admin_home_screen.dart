// lib/admin/admin_home_screen.dart
import 'package:flutter/material.dart';
import '../models/bus_route.dart';
import '../data/mock_data.dart';
import '../admin/route_editor_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  List<BusRoute> routes = [];

  @override
  void initState() {
    super.initState();
    routes = generateMockRoutes();
  }

  Future<void> _openEditorFor(BusRoute route) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RouteEditorScreen(route: route, connectEnds: false)),
    );
    if (result is BusRoute) {
      setState(() {
        final idx = routes.indexWhere((r) => r.id == result.id);
        if (idx >= 0) {
          routes[idx] = result;
        } else {
          routes.add(result);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin - Rotas')),
      body: ListView.builder(
        itemCount: routes.length,
        itemBuilder: (context, idx) {
          final r = routes[idx];
          return ListTile(
            title: Text(r.name),
            subtitle: Text('${r.stops.length} paradas'),
            onTap: () => _openEditorFor(r),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final newRoute = BusRoute(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: 'Nova Rota',
            color: '#4285F4',
            stops: [],
          );
          _openEditorFor(newRoute);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
