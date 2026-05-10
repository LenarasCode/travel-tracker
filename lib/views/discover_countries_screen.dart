import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:travel_tracker/services/cis_catalog_repository.dart';
import 'package:travel_tracker/widgets/catalog_image.dart';

/// Список стран СНГ из встроенного каталога.
class DiscoverCountriesScreen extends StatelessWidget {
  const DiscoverCountriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<CisCatalogRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Путеводитель СНГ'),
      ),
      body: FutureBuilder(
        future: repo.load(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Не удалось загрузить каталог:\n${snap.error}'));
          }
          final catalog = snap.data!;
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.72,
            ),
            itemCount: catalog.countries.length,
            itemBuilder: (context, i) {
              final c = catalog.countries[i];
              return Material(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push('/discover/${c.id}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: CatalogImage(
                          path: c.heroImageUrl,
                          fit: BoxFit.cover,
                          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(0)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${c.flagEmoji} ${c.name}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${c.cities.length} городов',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
