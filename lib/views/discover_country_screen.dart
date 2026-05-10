import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:travel_tracker/services/cis_catalog_repository.dart';
import 'package:travel_tracker/widgets/catalog_image.dart';

class DiscoverCountryScreen extends StatelessWidget {
  const DiscoverCountryScreen({super.key, required this.countryId});

  final String countryId;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<CisCatalogRepository>();

    return Scaffold(
      body: FutureBuilder(
        future: repo.load(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final country = snap.data!.countryById(countryId);
          if (country == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Страна не найдена'),
                  TextButton(onPressed: () => context.pop(), child: const Text('Назад')),
                ],
              ),
            );
          }

          final scheme = Theme.of(context).colorScheme;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsetsDirectional.only(start: 48, bottom: 14),
                  title: Text(
                    '${country.flagEmoji} ${country.name}',
                    style: const TextStyle(shadows: [Shadow(blurRadius: 8, color: Colors.black54)]),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CatalogImage(path: country.heroImageUrl, fit: BoxFit.cover),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.15),
                              scheme.surface.withValues(alpha: 0.95),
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
                    Text(country.overview, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5)),
                    const SizedBox(height: 16),
                    Text(
                      'Интересные факты',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    for (final f in country.facts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.auto_awesome, size: 18, color: scheme.primary),
                            const SizedBox(width: 8),
                            Expanded(child: Text(f)),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      'Города для туризма',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                  ]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final city = country.cities[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Material(
                          color: scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(18),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => context.push('/discover/$countryId/city/${city.id}'),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 108,
                                  height: 108,
                                  child: CatalogImage(
                                    path: city.coverImageUrl,
                                    width: 108,
                                    height: 108,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          city.name,
                                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          city.subtitle,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded),
                                const SizedBox(width: 4),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: country.cities.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
      ),
    );
  }
}
