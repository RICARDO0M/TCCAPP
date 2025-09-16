// lib/screens/route_map_screen.dart
import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/bus_route.dart';
import '../services/directions_service.dart';

class RouteMapScreen extends StatefulWidget {
  final BusRoute route;
  const RouteMapScreen({super.key, required this.route});

  @override
  State<RouteMapScreen> createState() => _RouteMapScreenState();
}

class _RouteMapScreenState extends State<RouteMapScreen> {
  final Completer<GoogleMapController> _controller = Completer();

  bool _mapReady = !kIsWeb; // no mobile já pode renderizar de cara; no web espera um pouco
  bool _loading = false;

  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  // fallback: Centro de SP
  static const LatLng _fallbackCenter = LatLng(-23.550520, -46.633308);

  CameraPosition get _initialCamera {
    if (widget.route.stops.isNotEmpty) {
      final s = widget.route.stops.first;
      return CameraPosition(target: LatLng(s.latitude, s.longitude), zoom: 13);
    }
    return const CameraPosition(target: _fallbackCenter, zoom: 13);
    }

  @override
  void initState() {
    super.initState();

    // Web: dá um pequeno delay pra garantir que o JS do Maps foi injetado
    if (kIsWeb) {
      Future.delayed(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        setState(() => _mapReady = true);
        _buildMarkers();
        _buildPolyline();
      });
    } else {
      // Mobile/desktop
      _buildMarkers();
      _buildPolyline();
    }
  }

  void _buildMarkers() {
    _markers = widget.route.stops
        .map((s) => Marker(
              markerId: MarkerId(s.id),
              position: LatLng(s.latitude, s.longitude),
              infoWindow: InfoWindow(title: s.name),
            ))
        .toSet();
    setState(() {});
  }

  Future<void> _buildPolyline() async {
    final stops = widget.route.stops;
    if (stops.length < 2) {
      setState(() => _polylines = {});
      return;
    }

    setState(() => _loading = true);

    final List<LatLng> points = [];
    for (int i = 0; i < stops.length - 1; i++) {
      final origin = LatLng(stops[i].latitude, stops[i].longitude);
      final dest = LatLng(stops[i + 1].latitude, stops[i + 1].longitude);
      try {
        // Se quiser forçar usar a key direto (e evitar o proxy), passe apiKey: 'SUA_KEY'
        final seg = await DirectionsService.getRoutePolyline(
          origin: origin,
          destination: dest,
          // apiKey: 'SUA_GOOGLE_KEY_AQUI' // deixe comentado se estiver usando o backend proxy
        );
        if (seg.isNotEmpty) {
          if (points.isNotEmpty && points.last == seg.first) {
            points.addAll(seg.skip(1));
          } else {
            points.addAll(seg);
          }
        } else {
          // fallback em linha reta entre os pontos
          points..add(origin)..add(dest);
        }
      } catch (_) {
        // fallback em erro: linha reta
        points..add(origin)..add(dest);
      }
    }

    final poly = Polyline(
      polylineId: PolylineId(widget.route.id),
      color: Colors.blue,
      width: 5,
      points: points,
    );

    setState(() {
      _polylines = {poly};
      _loading = false;
    });

    // Ajusta a câmera pra enquadrar a rota
    _fitCameraToRoute();
  }

  Future<void> _fitCameraToRoute() async {
    if (widget.route.stops.isEmpty) return;
    try {
      final controller = await _controller.future;
      final latLngs = widget.route.stops
          .map((s) => LatLng(s.latitude, s.longitude))
          .toList();

      final bounds = _boundsFromLatLngs(latLngs);
      // Padding de 60 px pra não colar nas bordas
      await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
    } catch (_) {
      // Em alguns casos no web, newLatLngBounds pode lançar; ignora silenciosamente
    }
  }

  LatLngBounds _boundsFromLatLngs(List<LatLng> list) {
    double minLat = list.first.latitude;
    double maxLat = list.first.latitude;
    double minLng = list.first.longitude;
    double maxLng = list.first.longitude;

    for (final p in list) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    // Caso de todos os pontos muito próximos (ou únicos), dá um "acolchoado"
    if ((maxLat - minLat).abs() < 1e-5) {
      maxLat += 1e-4;
      minLat -= 1e-4;
    }
    if ((maxLng - minLng).abs() < 1e-5) {
      maxLng += 1e-4;
      minLng -= 1e-4;
    }

    final sw = LatLng(minLat, minLng);
    final ne = LatLng(maxLat, maxLng);
    return LatLngBounds(southwest: sw, northeast: ne);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mapa - ${widget.route.name}'),
        actions: [
          IconButton(
            tooltip: 'Recarregar rota',
            onPressed: _buildPolyline,
            icon: const Icon(Icons.refresh),
          )
        ],
      ),
      body: Stack(
        children: [
          if (_mapReady)
            GoogleMap(
              initialCameraPosition: _initialCamera,
              markers: _markers,
              polylines: _polylines,
              onMapCreated: (controller) {
                if (!_controller.isCompleted) {
                  _controller.complete(controller);
                }
                // tenta ajustar a câmera logo após criar
                _fitCameraToRoute();
              },
              zoomControlsEnabled: true,
            )
          else
            const Center(child: CircularProgressIndicator()),
          if (_loading)
            const Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text('Carregando rota...'),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
