// lib/services/directions_service.dart
import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_polyline_points/flutter_polyline_points.dart';

class DirectionsService {
  static const String backendBaseUrl = 'http://localhost:5000';

  static Future<List<LatLng>> getRouteFromProxy({
    required LatLng origin,
    required LatLng destination,
  }) async {
    final originStr = '${origin.latitude},${origin.longitude}';
    final destStr = '${destination.latitude},${destination.longitude}';
    final uri = Uri.parse('$backendBaseUrl/directions?origin=$originStr&destination=$destStr');

    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('directions proxy failed: ${resp.statusCode} ${resp.body}');
    }

    final data = json.decode(resp.body);
    final status = data['status'] as String? ?? 'UNKNOWN';
    if (status != 'OK') {
      final err = data['error_message'] ?? '';
      throw Exception('Google directions error: $status $err');
    }

    final routes = data['routes'] as List<dynamic>?;
    if (routes == null || routes.isEmpty) return [];
    final overview = routes[0];
    final polyline = overview['overview_polyline']?['points'] as String?;
    if (polyline == null) return [];
    final decoded = decodePolyline(polyline);
    print('Polyline points: $decoded'); // Adicione este print
    return decoded;
  }

  static Future<List<LatLng>> getRoutePolyline({
    required LatLng origin,
    required LatLng destination,
    String? apiKey,
  }) {
    if (apiKey != null && apiKey.isNotEmpty) {
      final originStr = '${origin.latitude},${origin.longitude}';
      final destStr = '${destination.latitude},${destination.longitude}';
      final uri = Uri.https('maps.googleapis.com', '/maps/api/directions/json', {
        'origin': originStr,
        'destination': destStr,
        'mode': 'driving',
        'key': apiKey,
      });
      return http.get(uri).then((resp) {
        if (resp.statusCode != 200) throw Exception('directions google failed: ${resp.statusCode}');
        final data = json.decode(resp.body);
        final status = data['status'] as String? ?? 'UNKNOWN';
        if (status != 'OK') throw Exception('Google directions error: $status');
        final routes = data['routes'] as List<dynamic>?;
        if (routes == null || routes.isEmpty) return <LatLng>[];
        final overview = routes[0];
        final polyline = overview['overview_polyline']?['points'] as String?;
        if (polyline == null) return <LatLng>[];
        return decodePolyline(polyline);
      });
    } else {
      return getRouteFromProxy(origin: origin, destination: destination);
    }
  }

  static List<LatLng> decodePolyline(String encoded) {
  PolylinePoints polylinePoints = PolylinePoints();
  List<PointLatLng> result = polylinePoints.decodePolyline(encoded);
  return result.map((p) => LatLng(p.latitude, p.longitude)).toList();
  }
}

void testDecodePolyline() {
  final points = DirectionsService.decodePolyline("jwvnCrds{GCBWx@Mb@r@^uB|IK`@?P?NxAZgAzCg@nAMVYXgAz@o@`@OBg@FU@OAOCUKm@e@m@c@SO[[g@[i@S]Ga@@QHMPCT?LDPFJd@R`Bd@H?h@Z^TJPTR^\\Zj@Xx@`@xAF`@Bx@Ft@A^Jb@L^v@vBhBlE`AnCf@`BdApDn@jCR|@VlAVv@\\h@NR~@j@z@b@L?`ElBvDdBzAt@f@Zh@f@l@v@hA`BtB~CpDfHt@pAjA`B\\l@DJHH\\\\r@p@vAdAz@l@@N@FFPP\\t@v@dBpBJHTH\\AREj@WRBJDD?HCBE?M\\c@dBqBv@cAnBjCMPc@j@QVkB~BcBpB}DpEwA~A");
print(points);
}