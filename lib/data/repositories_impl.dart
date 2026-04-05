import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/entities.dart';

class MapRepositoryImpl implements IMapRepository {
  final Dio dio;
  MapRepositoryImpl(this.dio);

  @override
  Future<RouteData> getRoute(LatLng userLoc, LatLng start, LatLng end) async {
    try {
      final response = await dio.get(
        'http://router.project-osrm.org/route/v1/driving/'
        '${userLoc.longitude},${userLoc.latitude};'
        '${start.longitude},${start.latitude};'
        '${end.longitude},${end.latitude}'
        '?overview=full&geometries=geojson',
      );

      final route = response.data['routes'][0];
      final geometry = route['geometry']['coordinates'] as List;

      final polyline = geometry
          .map((coord) => LatLng(coord[1], coord[0]))
          .toList();

      final startAddress = await getAddressFromLatLng(start);
      final endAddress = await getAddressFromLatLng(end);

      return RouteData(
        startPoint: start,
        endPoint: end,
        startAddress: startAddress,
        endAddress: endAddress,
        distanceKm: route['distance'] / 1000.0,
        durationMin: route['duration'] / 60.0,
        polyline: polyline,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Ошибка расчета составного маршрута.');
    }
  }

  @override
  Future<String> getAddressFromLatLng(LatLng point) async {
    try {
      final response = await dio.get(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=${point.latitude}&lon=${point.longitude}&accept-language=ru',
      );
      final address = response.data['address'];
      return address['road'] ??
          address['city'] ??
          address['village'] ??
          'Неизвестный адрес';
    } catch (e) {
      return 'Адрес не найден';
    }
  }
}

class LocationRepositoryImpl implements ILocationRepository {
  @override
  Future<LatLng> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('Службы геолокации отключены.');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Доступ к геолокации запрещен.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Геолокация навсегда запрещена в настройках.');
    }

    final position = await Geolocator.getCurrentPosition();
    return LatLng(position.latitude, position.longitude);
  }
}

class HistoryRepositoryImpl implements IHistoryRepository {
  final SharedPreferences prefs;
  HistoryRepositoryImpl(this.prefs);

  static const String _key = 'route_history';

  @override
  Future<List<RouteData>> getHistory() async {
    final jsonList = prefs.getStringList(_key) ?? [];
    return jsonList
        .map((item) => RouteData.fromJson(jsonDecode(item)))
        .toList();
  }

  @override
  Future<void> saveRoute(RouteData route) async {
    final history = await getHistory();
    history.insert(0, route);
    final jsonList = history.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_key, jsonList);
  }
}
