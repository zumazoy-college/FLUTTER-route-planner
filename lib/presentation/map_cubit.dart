import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../domain/entities.dart';

class MapState {
  final LatLng? startPoint;
  final LatLng? endPoint;
  final RouteData? routeData;
  final bool isLoading;
  final String? errorMessage;
  final LatLng? currentLocation;

  MapState({
    this.startPoint,
    this.endPoint,
    this.routeData,
    this.isLoading = false,
    this.errorMessage,
    this.currentLocation,
  });

  MapState copyWith({
    LatLng? startPoint,
    LatLng? endPoint,
    RouteData? routeData,
    bool? isLoading,
    String? errorMessage,
    LatLng? currentLocation,
    bool clearRoute = false,
  }) {
    return MapState(
      startPoint: startPoint ?? this.startPoint,
      endPoint: endPoint ?? this.endPoint,
      routeData: clearRoute ? null : (routeData ?? this.routeData),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      currentLocation: currentLocation ?? this.currentLocation,
    );
  }
}

class MapCubit extends Cubit<MapState> {
  final IMapRepository _mapRepo;
  final ILocationRepository _locRepo;
  final IHistoryRepository _histRepo;

  MapCubit(this._mapRepo, this._locRepo, this._histRepo) : super(MapState());

  Future<void> fetchCurrentLocation() async {
    try {
      emit(state.copyWith(isLoading: true));
      final loc = await _locRepo.getCurrentLocation();
      emit(state.copyWith(currentLocation: loc, isLoading: false));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString(), isLoading: false));
    }
  }

  void selectPoint(LatLng point) async {
    if (state.startPoint == null) {
      emit(state.copyWith(startPoint: point));
    } else if (state.endPoint == null) {
      emit(state.copyWith(endPoint: point));

      if (state.currentLocation != null) {
        _buildFullRoute(state.currentLocation!, state.startPoint!, point);
      } else {
        await fetchCurrentLocation();
        if (state.currentLocation != null) {
          _buildFullRoute(state.currentLocation!, state.startPoint!, point);
        } else {
          emit(
            state.copyWith(
              errorMessage:
                  'Не удалось определить ваше местоположение для расчета пути до старта',
            ),
          );
        }
      }
    }
  }

  Future<void> _buildFullRoute(LatLng user, LatLng start, LatLng end) async {
    try {
      emit(state.copyWith(isLoading: true));
      final route = await _mapRepo.getRoute(user, start, end);
      await _histRepo.saveRoute(route);
      emit(state.copyWith(routeData: route, isLoading: false));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString(), isLoading: false));
    }
  }

  void reset() {
    emit(MapState(currentLocation: state.currentLocation));
  }
}
