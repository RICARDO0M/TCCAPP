// lib/data/mock_data.dart
import '../models/bus_route.dart';
import '../models/bus_stop.dart';

List<BusRoute> generateMockRoutes() {
  return [
    BusRoute(
      id: 'r1',
      name: 'Rota Exemplo 1',
      color: '#FF5722',
      stops: [
        BusStop(id: 's1', name: 'Ponto A', latitude: -23.550520, longitude: -46.633308),
        BusStop(id: 's2', name: 'Ponto B', latitude: -23.559616, longitude: -46.658043),
      ],
    ),
    BusRoute(
      id: 'r2',
      name: 'Rota Exemplo 2',
      color: '#4285F4',
      stops: [
        BusStop(id: 's3', name: 'Ponto C', latitude: -23.548, longitude: -46.635),
        BusStop(id: 's4', name: 'Ponto D', latitude: -23.560, longitude: -46.650),
      ],
    ),
  ];
}
