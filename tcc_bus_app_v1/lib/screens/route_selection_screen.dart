// lib/screens/route_selection_screen.dart
import 'package:flutter/material.dart';
import 'package:tcc_bus_app_v1/services/directions_service.dart';
import '../models/bus_route.dart';
import '../data/mock_data.dart';
import 'route_map_screen.dart';

class RouteSelectionScreen extends StatefulWidget {
  const RouteSelectionScreen({super.key});

  @override
  State<RouteSelectionScreen> createState() => _RouteSelectionScreenState();
}

class _RouteSelectionScreenState extends State<RouteSelectionScreen> {
  late List<BusRoute> routes;

  @override
  void initState() {
    super.initState();
    testDecodePolyline();
    routes = generateMockRoutes();
  }

  void _openMapFor(BusRoute route) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RouteMapScreen(route: route)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Selecione a Rota')),
      body: ListView.builder(
        itemCount: routes.length,
        itemBuilder: (context, index) {
          final r = routes[index];
          return ListTile(
            title: Text(r.name),
            subtitle: Text('${r.stops.length} paradas'),
            onTap: () => _openMapFor(r),
          );
        },
      ),
    );
  }
}
