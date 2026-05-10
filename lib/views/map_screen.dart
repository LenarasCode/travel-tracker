import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:travel_tracker/providers/place_list_provider.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Карта путешествий'),
      ),
      body: Consumer<PlaceListProvider>(
        builder: (context, provider, _) {
          if (provider.loading && provider.places.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          final places = provider.places;
          final center = places.isEmpty
              ? const LatLng(55.7558, 37.6173)
              : LatLng(places.first.latitude, places.first.longitude);

          return FlutterMap(
            options: MapOptions(
              initialCenter: center,
              initialZoom: places.length <= 1 ? 5 : 4,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.traveltracker.travel_tracker',
              ),
              MarkerLayer(
                markers: [
                  for (final p in places)
                    Marker(
                      point: LatLng(p.latitude, p.longitude),
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      child: GestureDetector(
                        onTap: () => context.push('/place/${p.id}'),
                        child: Icon(
                          p.isVisited ? Icons.location_on : Icons.flag_circle_outlined,
                          color: p.isVisited ? Colors.teal.shade700 : Colors.deepOrange.shade600,
                          size: 44,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
