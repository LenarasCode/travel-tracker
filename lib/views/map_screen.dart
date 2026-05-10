import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:travel_tracker/providers/place_list_provider.dart';

/// Карта в тёмном стиле (Carto DB), маркеры в цветах темы.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Карта путешествий'),
      ),
      body: Consumer<PlaceListProvider>(
        builder: (context, provider, _) {
          if (provider.loading && provider.places.isEmpty) {
            return Center(child: CircularProgressIndicator(color: scheme.primary));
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
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.traveltracker.travel_tracker',
              ),
              MarkerLayer(
                markers: [
                  for (final p in places)
                    Marker(
                      point: LatLng(p.latitude, p.longitude),
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      child: GestureDetector(
                        onTap: () => context.push('/place/${p.id}'),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 10,
                                spreadRadius: 1,
                                color: Colors.black.withValues(alpha: 0.45),
                              ),
                            ],
                          ),
                          child: Icon(
                            p.isVisited ? Icons.location_on_rounded : Icons.flag_circle_rounded,
                            color: p.isVisited ? scheme.primary : scheme.tertiary,
                            size: 46,
                          ),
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
