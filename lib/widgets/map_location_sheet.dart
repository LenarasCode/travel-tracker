import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Выбор координаты тапом по карте (OpenStreetMap).
class MapLocationSheet extends StatefulWidget {
  const MapLocationSheet({
    super.key,
    required this.initial,
  });

  final LatLng initial;

  @override
  State<MapLocationSheet> createState() => _MapLocationSheetState();
}

class _MapLocationSheetState extends State<MapLocationSheet> {
  late LatLng _point;

  @override
  void initState() {
    super.initState();
    _point = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Тапните по карте',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Координаты: ${_point.latitude.toStringAsFixed(5)}, ${_point.longitude.toStringAsFixed(5)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: _point,
                    initialZoom: 5,
                    onTap: (tapPosition, latlng) {
                      setState(() => _point = latlng);
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
                      subdomains: const ['a', 'b', 'c', 'd'],
                      userAgentPackageName: 'com.traveltracker.travel_tracker',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _point,
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          child: Icon(Icons.location_on_rounded, color: Theme.of(context).colorScheme.primary, size: 48),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Отмена'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(_point),
                  child: const Text('Готово'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
