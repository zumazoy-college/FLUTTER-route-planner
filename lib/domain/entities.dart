import 'package:latlong2/latlong.dart';

class RouteData {
  final LatLng startPoint;
  final LatLng endPoint;
  final String startAddress;
  final String endAddress;
  final double distanceKm;
  final double durationMin;
  final List<LatLng> polyline;
  final DateTime createdAt;

  RouteData({
    required this.startPoint,
    required this.endPoint,
    required this.startAddress,
    required this.endAddress,
    required this.distanceKm,
    required this.durationMin,
    required this.polyline,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'startLat': startPoint.latitude,
    'startLng': startPoint.longitude,
    'endLat': endPoint.latitude,
    'endLng': endPoint.longitude,
    'startAddress': startAddress,
    'endAddress': endAddress,
    'distanceKm': distanceKm,
    'durationMin': durationMin,
    'createdAt': createdAt.toIso8601String(),
  };

  factory RouteData.fromJson(Map<String, dynamic> json) => RouteData(
    startPoint: LatLng(json['startLat'], json['startLng']),
    endPoint: LatLng(json['endLat'], json['endLng']),
    startAddress: json['startAddress'],
    endAddress: json['endAddress'],
    distanceKm: json['distanceKm'],
    durationMin: json['durationMin'],
    polyline: [], // пустой для истории и экономии места
    createdAt: DateTime.parse(json['createdAt']),
  );
}

abstract class IMapRepository {
  Future<RouteData> getRoute(LatLng userLoc, LatLng start, LatLng end);
  Future<String> getAddressFromLatLng(LatLng point);
}

abstract class ILocationRepository {
  Future<LatLng> getCurrentLocation();
}

abstract class IHistoryRepository {
  Future<void> saveRoute(RouteData route);
  Future<List<RouteData>> getHistory();
}
