import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:travel_tracker/services/cis_catalog_repository.dart';
import 'package:travel_tracker/widgets/catalog_image.dart';

class DiscoverCityScreen extends StatelessWidget {
  const DiscoverCityScreen({
    super.key,
    required this.countryId,
    required this.cityId,
  });

  final String countryId;
  final String cityId;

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
          if (country == null || city == null) {
            return Center(
              child: TextButton(onPressed: () => context.pop(), child: const Text('Назад')),
            );
          }

          final scheme = Theme.of(context).colorScheme;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(city.name),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CatalogImage(path: city.coverImageUrl, fit: BoxFit.cover),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.2),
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
                      city.subtitle,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(color: scheme.primary),
                    ),
                    const SizedBox(height: 10),
                    Text(city.description, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5)),
                    const SizedBox(height: 20),
                    Text(
                      'Места и маршруты',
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
                    (context, i) {
                      final a = city.attractions[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Material(
                          color: scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(20),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => context.push('/discover/$countryId/city/$cityId/place/${a.id}'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(
                                  height: 160,
                                  child: CatalogImage(path: a.imageUrl, fit: BoxFit.cover),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        a.name,
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        a.tagline,
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: city.attractions.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          );
        },
      ),
    );
  }
}
