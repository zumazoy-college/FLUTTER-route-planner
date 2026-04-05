import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:route_planner/domain/entities.dart';
import 'history_screen.dart';
import 'map_cubit.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    context.read<MapCubit>().fetchCurrentLocation();
  }

  void _fitRoute(RouteData route) {
    final bounds = LatLngBounds.fromPoints(route.polyline);
    _mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(50)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Карта маршрутов'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => HistoryScreen()),
            ),
          ),
        ],
      ),
      body: BlocConsumer<MapCubit, MapState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
          if (state.routeData != null) {
            _fitRoute(state.routeData!);
          }
        },
        builder: (context, state) {
          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: const LatLng(
                    55.751244,
                    37.618423,
                  ), // Москва по умолчанию
                  initialZoom: 10,
                  onTap: (tapPosition, point) =>
                      context.read<MapCubit>().selectPoint(point),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.zumazoy.route_planner',
                  ),
                  if (state.routeData != null)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: state.routeData!.polyline,
                          color: Colors.blueAccent,
                          strokeWidth: 4.0,
                        ),
                      ],
                    ),
                  MarkerLayer(
                    markers: [
                      if (state.currentLocation != null)
                        Marker(
                          point: state.currentLocation!,
                          child: const Icon(
                            Icons.my_location,
                            color: Colors.blue,
                            size: 30,
                          ),
                        ),
                      if (state.startPoint != null)
                        Marker(
                          point: state.startPoint!,
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.green,
                            size: 40,
                          ),
                        ),
                      if (state.endPoint != null)
                        Marker(
                          point: state.endPoint!,
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 40,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              if (state.routeData != null)
                Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ваш путь начнется от текущего местоположения',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text('Точка А: ${state.routeData!.startAddress}'),
                          Text('Точка Б: ${state.routeData!.endAddress}'),
                          Divider(),
                          Text(
                            'Общая дистанция: ${state.routeData!.distanceKm.toStringAsFixed(2)} км',
                          ),
                          Text(
                            'Общее время (с учетом доезда): ${state.routeData!.durationMin.toStringAsFixed(0)} мин',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (state.isLoading)
                const Center(child: CircularProgressIndicator()),
            ],
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'loc',
            child: const Icon(Icons.my_location),
            onPressed: () {
              final cubit = context.read<MapCubit>();
              if (cubit.state.currentLocation != null) {
                _mapController.move(cubit.state.currentLocation!, 15);
              } else {
                cubit.fetchCurrentLocation();
              }
            },
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'reset',
            backgroundColor: Colors.redAccent,
            child: const Icon(Icons.clear),
            onPressed: () => context.read<MapCubit>().reset(),
          ),
        ],
      ),
    );
  }
}
