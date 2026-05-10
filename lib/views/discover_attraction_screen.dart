import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:travel_tracker/models/place_form_prefill.dart';
import 'package:travel_tracker/services/cis_catalog_repository.dart';
import 'package:travel_tracker/widgets/catalog_image.dart';

class DiscoverAttractionScreen extends StatelessWidget {
  const DiscoverAttractionScreen({
    super.key,
    required this.countryId,
    required this.cityId,
    required this.placeId,
  });

  final String countryId;
  final String cityId;
  final String placeId;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<CisCatalogRepository>();

    return Scaffold(
      body: FutureBuilder(
        future: repo.load(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final country = snap.data!.countryById(countryId);
          final city = country?.cityById(cityId);
          final place = city?.attractionById(placeId);
          if (country == null || city == null || place == null) {
            return Center(child: TextButton(onPressed: () => context.pop(), child: const Text('Назад')));
          }

          final scheme = Theme.of(context).colorScheme;

          final notes = StringBuffer()
            ..writeln(place.description)
            ..writeln()
            ..writeln('Город: ${city.name}, ${country.name}')
            ..writeln('Координаты: ${place.latitude}, ${place.longitude}')
            ..writeln()
            ..writeln('Советы:')
            ..writeln(place.tips.map((e) => '• $e').join('\n'))
            ..writeln()
            ..writeln('Иллюстрация: локальный файл из каталога assets/images/');

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    place.name,
                    maxLines: 2,
                    style: const TextStyle(shadows: [Shadow(blurRadius: 10, color: Colors.black54)]),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CatalogImage(path: place.imageUrl, fit: BoxFit.cover),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.1),
                              scheme.surface,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(
                      place.tagline,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 14),
                    Text(place.description, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55)),
                    const SizedBox(height: 20),
                    Text(
                      'Практические советы',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    for (final t in place.tips)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check_circle_outline, size: 20, color: scheme.primary),
                            const SizedBox(width: 8),
                            Expanded(child: Text(t)),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () {
                        context.push(
                          '/place/new',
                          extra: PlaceFormPrefill(
                            title: '${place.name}, ${city.name}',
                            notes: notes.toString(),
                            latitude: place.latitude,
                            longitude: place.longitude,
                            asPlanned: true,
                            suggestedPlannedDate: DateTime.now().add(const Duration(days: 30)),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_location_alt_rounded),
                      label: const Text('Добавить в мои места'),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/map'),
                      icon: const Icon(Icons.map_rounded),
                      label: const Text('Открыть карту приложения'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
