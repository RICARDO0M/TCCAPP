// lib/screens/route_editor_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/bus_route.dart';
import '../models/bus_stop.dart';
import '../services/directions_service.dart';

class RouteEditorScreen extends StatefulWidget {
  final BusRoute? route;
  final bool connectEnds;

  const RouteEditorScreen({super.key, this.route, this.connectEnds = false});

  @override
  State<RouteEditorScreen> createState() => _RouteEditorScreenState();
}

class _RouteEditorScreenState extends State<RouteEditorScreen> {
  late BusRoute editingRoute;
  final Completer<GoogleMapController> _mapController = Completer();
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  bool _loadingRoute = false;

  static const CameraPosition _initialCamera = CameraPosition(
    target: LatLng(-23.550520, -46.633308), // exemplo: São Paulo
    zoom: 13,
  );

  @override
  void initState() {
    super.initState();
    editingRoute = widget.route != null
        ? BusRoute.fromMap(widget.route!.toMap())
        : BusRoute(id: DateTime.now().millisecondsSinceEpoch.toString(), name: 'Nova rota', color: '#4285F4', stops: []);
    _rebuildMarkers();
    _rebuildPolylines();
  }

  void _rebuildMarkers() {
    _markers = editingRoute.stops
        .asMap()
        .entries
        .map((e) => Marker(
              markerId: MarkerId(e.value.id),
              position: LatLng(e.value.lat, e.value.lng),
              infoWindow: InfoWindow(title: e.value.name, snippet: 'Ordem ${e.key + 1}'),
              draggable: true,
              onDragEnd: (pos) {
                setState(() {
                  editingRoute.stops[e.key] = editingRoute.stops[e.key].copyWith(lat: pos.latitude, lng: pos.longitude);
                  _rebuildMarkers();
                  _rebuildPolylines();
                });
              },
            ))
        .toSet();
  }

  Future<void> _rebuildPolylines() async {
    setState(() {
      _loadingRoute = true;
    });

    List<LatLng> allPoints = [];

    final stops = editingRoute.stops;
    if (stops.length < 2) {
      setState(() {
        _polylines = {};
        _loadingRoute = false;
      });
      return;
    }

    // chama Directions para cada trecho entre stops consecutivas
    for (int i = 0; i < stops.length - 1; i++) {
      final origin = LatLng(stops[i].lat, stops[i].lng);
      final dest = LatLng(stops[i + 1].lat, stops[i + 1].lng);
      try {
        final seg = await DirectionsService.getRouteFromProxy(origin: origin, destination: dest);
        if (seg.isNotEmpty) {
          // evita duplicar pontos no "join"
          if (allPoints.isNotEmpty && allPoints.last == seg.first) {
            allPoints.addAll(seg.skip(1));
          } else {
            allPoints.addAll(seg);
          }
        } else {
          // fallback: linha direta
          allPoints.add(origin);
          allPoints.add(dest);
        }
      } catch (e) {
        // em caso de erro chamamos linha reta como fallback
        allPoints.add(LatLng(origin.latitude, origin.longitude));
        allPoints.add(LatLng(dest.latitude, dest.longitude));
      }
    }

    // se connectEnds verdadeiro, adiciona trecho final->início
    if (widget.connectEnds && stops.length > 2) {
      final origin = LatLng(stops.last.lat, stops.last.lng);
      final dest = LatLng(stops.first.lat, stops.first.lng);
      try {
        final seg = await DirectionsService.getRouteFromProxy(origin: origin, destination: dest);
        if (seg.isNotEmpty) {
          if (allPoints.isNotEmpty && allPoints.last == seg.first) {
            allPoints.addAll(seg.skip(1));
          } else {
            allPoints.addAll(seg);
          }
        } else {
          allPoints.add(origin);
          allPoints.add(dest);
        }
      } catch (_) {}
    }

    // cria Polyline
    final polyline = Polyline(
      polylineId: PolylineId(editingRoute.id),
      points: allPoints,
      width: 5,
    );

    setState(() {
      _polylines = {polyline};
      _loadingRoute = false;
    });
  }

  void _onMapTapped(LatLng pos) {
    final newStop = BusStop(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Parada ${editingRoute.stops.length + 1}',
      lat: pos.latitude,
      lng: pos.longitude,
    );
    setState(() {
      editingRoute.stops.add(newStop);
      _rebuildMarkers();
    });
    _rebuildPolylines();
  }

  void _removeStopAtIndex(int idx) {
    setState(() {
      editingRoute.stops.removeAt(idx);
      _rebuildMarkers();
      _rebuildPolylines();
    });
  }

  Future<void> _saveAndExit() async {
    // retorna a rota editada para a tela anterior
    Navigator.of(context).pop(editingRoute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Editor de Rota - ${editingRoute.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveAndExit,
            tooltip: 'Salvar rota',
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _initialCamera,
            onMapCreated: (controller) => _mapController.complete(controller),
            markers: _markers,
            polylines: _polylines,
            onTap: _onMapTapped,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: true,
          ),
          if (_loadingRoute)
            const Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: Card(
                            elevation: 2,
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text('Atualizando rota...'))
                            ),
              ),
            ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: 'recalc',
                  onPressed: _rebuildPolylines,
                  tooltip: 'Recalcular rota',
                  child: const Icon(Icons.alt_route),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  heroTag: 'list',
                  onPressed: () async {
                    // mostra lista de paradas com opção de remover
                    final idx = await showModalBottomSheet<int>(
                        context: context,
                        builder: (_) {
                          return ListView.builder(
                            itemCount: editingRoute.stops.length,
                            itemBuilder: (context, index) {
                              final s = editingRoute.stops[index];
                              return ListTile(
                                title: Text(s.name),
                                subtitle: Text('${s.lat.toStringAsFixed(5)}, ${s.lng.toStringAsFixed(5)}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => Navigator.of(context).pop(index),
                                ),
                              );
                            },
                          );
                        });
                    if (idx != null) {
                      _removeStopAtIndex(idx);
                    }
                  },
                  tooltip: 'Lista de paradas',
                  child: const Icon(Icons.list),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
