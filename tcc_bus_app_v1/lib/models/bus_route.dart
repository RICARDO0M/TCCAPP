// lib/models/bus_route.dart
import 'bus_stop.dart';

class BusRoute {
  String id;
  String name;
  String color;
  List<BusStop> stops;

  BusRoute({
    required this.id,
    required this.name,
    this.color = '#4285F4',
    List<BusStop>? stops,
  }) : stops = stops ?? [];

  BusRoute copyWith({
    String? id,
    String? name,
    String? color,
    List<BusStop>? stops,
  }) {
    return BusRoute(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      stops: stops ?? List<BusStop>.from(this.stops),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'stops': stops.map((s) => s.toMap()).toList(),
    };
  }

  factory BusRoute.fromMap(Map<String, dynamic> map) {
    return BusRoute(
      id: map['id'].toString(),
      name: map['name']?.toString() ?? '',
      color: map['color']?.toString() ?? '#4285F4',
      stops: map['stops'] != null
          ? List<BusStop>.from((map['stops'] as List).map((m) => BusStop.fromMap(Map<String, dynamic>.from(m))))
          : [],
    );
  }
}
