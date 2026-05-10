import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:travel_tracker/models/place_filter.dart';
import 'package:travel_tracker/providers/place_list_provider.dart';
import 'package:travel_tracker/widgets/empty_places.dart';
import 'package:travel_tracker/widgets/place_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Travel Tracker',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              'Ваши города и маршруты',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Путеводитель СНГ',
            onPressed: () => context.push('/discover'),
            icon: const Icon(Icons.travel_explore_rounded),
          ),
          IconButton(
            tooltip: 'Карта маршрутов',
            onPressed: () => context.push('/map'),
            icon: const Icon(Icons.map_rounded),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    scheme.surfaceContainerLowest,
                    scheme.surface,
                    scheme.primaryContainer.withValues(alpha: 0.14),
                    scheme.surfaceContainerLow,
                  ],
                  stops: const [0, 0.35, 0.72, 1],
                ),
              ),
            ),
          ),
          Consumer<PlaceListProvider>(
            builder: (context, provider, _) {
              if (provider.loading && provider.places.isEmpty) {
                return Center(child: CircularProgressIndicator(color: scheme.primary));
              }
              if (provider.error != null && provider.places.isEmpty) {
                return _ErrorState(message: provider.error!, onRetry: provider.load);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: MediaQuery.paddingOf(context).top + kToolbarHeight + 8),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: SegmentedButton<PlaceFilter>(
                      segments: const [
                        ButtonSegment(
                          value: PlaceFilter.all,
                          label: Text('Все'),
                          icon: Icon(Icons.public_rounded, size: 18),
                        ),
                        ButtonSegment(
                          value: PlaceFilter.visited,
                          label: Text('Были'),
                          icon: Icon(Icons.verified_rounded, size: 18),
                        ),
                        ButtonSegment(
                          value: PlaceFilter.planned,
                          label: Text('Планы'),
                          icon: Icon(Icons.flag_rounded, size: 18),
                        ),
                      ],
                      selected: {provider.filter},
                      onSelectionChanged: (s) => provider.setFilter(s.first),
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      color: scheme.primary,
                      onRefresh: provider.load,
                      child: provider.visiblePlaces.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(
                                  height: MediaQuery.sizeOf(context).height * 0.52,
                                  child: EmptyPlaces(onAdd: () => context.push('/place/new')),
                                ),
                              ],
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 100, top: 4),
                              itemCount: provider.visiblePlaces.length,
                              itemBuilder: (context, i) {
                                return PlaceCard(place: provider.visiblePlaces[i]);
                              },
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/place/new'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Новое место'),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_rounded, size: 64, color: scheme.error),
            const SizedBox(height: 12),
            Text(
              'Не удалось загрузить данные',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Повторить')),
          ],
        ),
      ),
    );
  }
}
