import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import '../domain/entities.dart';

class HistoryScreen extends StatelessWidget {
  final IHistoryRepository _repo = GetIt.I<IHistoryRepository>();

  HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('История маршрутов')),
      body: FutureBuilder<List<RouteData>>(
        future: _repo.getHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('История пуста'));
          }
          final history = snapshot.data!;
          return ListView.builder(
            itemCount: history.length,
            itemBuilder: (context, index) {
              final route = history[index];
              return ListTile(
                title: Text('${route.startAddress} -> ${route.endAddress}'),
                subtitle: Text(
                  '${route.distanceKm.toStringAsFixed(2)} км | ${route.durationMin.toStringAsFixed(0)} мин\n'
                  '${DateFormat('dd.MM.yyyy HH:mm').format(route.createdAt)}',
                ),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}
