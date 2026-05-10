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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Tracker'),
        actions: [
          IconButton(
            tooltip: 'Карта',
            onPressed: () => context.push('/map'),
            icon: const Icon(Icons.map_outlined),
          ),
        ],
      ),
      body: Consumer<PlaceListProvider>(
        builder: (context, provider, _) {
          if (provider.loading && provider.places.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null && provider.places.isEmpty) {
            return _ErrorState(
              message: provider.error!,
              onRetry: provider.load,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: SegmentedButton<PlaceFilter>(
                  segments: const [
                    ButtonSegment(value: PlaceFilter.all, label: Text('Все'), icon: Icon(Icons.list_alt)),
                    ButtonSegment(
                      value: PlaceFilter.visited,
                      label: Text('Были'),
                      icon: Icon(Icons.verified_outlined),
                    ),
                    ButtonSegment(
                      value: PlaceFilter.planned,
                      label: Text('Планы'),
                      icon: Icon(Icons.flag_outlined),
                    ),
                  ],
                  selected: {provider.filter},
                  onSelectionChanged: (s) {
                    provider.setFilter(s.first);
                  },
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: provider.load,
                  child: provider.visiblePlaces.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: MediaQuery.sizeOf(context).height * 0.55,
                              child: EmptyPlaces(onAdd: () => context.push('/place/new')),
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 88),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/place/new'),
        icon: const Icon(Icons.add_location_alt_outlined),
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
            Icon(Icons.cloud_off_outlined, size: 64, color: scheme.error),
            const SizedBox(height: 12),
            Text(
              'Не удалось загрузить данные',
              style: Theme.of(context).textTheme.titleMedium,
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
