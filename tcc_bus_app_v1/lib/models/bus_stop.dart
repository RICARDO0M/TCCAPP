// lib/models/bus_stop.dart
class BusStop {
  String id;
  String name;
  double latitude;
  double longitude;

  // Aceita tanto (latitude, longitude) quanto (lat, lng) para compatibilidade
  BusStop({
    required this.id,
    required this.name,
    double? latitude,
    double? longitude,
    double? lat,
    double? lng,
  })  : latitude = latitude ?? lat ?? 0.0,
        longitude = longitude ?? lng ?? 0.0;

  double get lat => latitude;
  double get lng => longitude;

  BusStop copyWith({
    String? id,
    String? name,
    double? latitude,
    double? longitude,
    double? lat,
    double? lng,
  }) {
    return BusStop(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? lat ?? this.latitude,
      longitude: longitude ?? lng ?? this.longitude,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      // campos redundantes para compatibilidade
      'lat': latitude,
      'lng': longitude,
    };
  }

  factory BusStop.fromMap(Map<String, dynamic> map) {
    if (map.isEmpty) {
      throw ArgumentError('map is empty');
    }
    // aceita tanto 'latitude'/'longitude' quanto 'lat'/'lng'
    double? latVal;
    double? lngVal;
    if (map['latitude'] != null) latVal = (map['latitude'] as num).toDouble();
    if (map['longitude'] != null) lngVal = (map['longitude'] as num).toDouble();
    if (latVal == null && map['lat'] != null) latVal = (map['lat'] as num).toDouble();
    if (lngVal == null && map['lng'] != null) lngVal = (map['lng'] as num).toDouble();

    return BusStop(
      id: map['id'].toString(),
      name: map['name']?.toString() ?? '',
      latitude: latVal ?? 0.0,
      longitude: lngVal ?? 0.0,
    );
  }
}
