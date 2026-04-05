import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'domain/entities.dart';
import 'data/repositories_impl.dart';
import 'presentation/map_cubit.dart';
import 'presentation/map_screen.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  await dotenv.load();

  // External
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => prefs);

  final dio = Dio();
  dio.options.headers['User-Agent'] =
      'com.zumazoy.route_planner (${dotenv.env['MAIL']})';
  sl.registerLazySingleton(() => dio);

  // Repositories
  sl.registerLazySingleton<IMapRepository>(() => MapRepositoryImpl(sl()));
  sl.registerLazySingleton<ILocationRepository>(() => LocationRepositoryImpl());
  sl.registerLazySingleton<IHistoryRepository>(
    () => HistoryRepositoryImpl(sl()),
  );

  // Cubits
  sl.registerFactory(() => MapCubit(sl(), sl(), sl()));
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const RouteApp());
}

class RouteApp extends StatelessWidget {
  const RouteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Карты и Маршруты',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: BlocProvider(create: (_) => sl<MapCubit>(), child: MapScreen()),
    );
  }
}
