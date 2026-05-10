import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:travel_tracker/models/place.dart';
import 'package:travel_tracker/providers/place_list_provider.dart';
import 'package:travel_tracker/repositories/place_repository.dart';

class PlaceDetailScreen extends StatelessWidget {
  const PlaceDetailScreen({super.key, required this.placeId});

  final String placeId;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<PlaceRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Место'),
        actions: [
          IconButton(
            tooltip: 'Редактировать',
            onPressed: () => context.push('/place/$placeId/edit'),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: FutureBuilder<Place?>(
        future: repo.getById(placeId),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final place = snapshot.data;
          if (place == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Место не найдено или удалено.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.pop(),
                      child: const Text('Назад'),
                    ),
                  ],
                ),
              ),
            );
          }

          final scheme = Theme.of(context).colorScheme;
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              if (place.photoUrl != null && place.photoUrl!.isNotEmpty)
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Image.network(
                    place.photoUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: scheme.surfaceContainerHighest,
                      alignment: Alignment.center,
                      child: Icon(Icons.broken_image_outlined, color: scheme.onSurfaceVariant, size: 48),
                    ),
                  ),
                )
              else
                Container(
                  height: 180,
                  color: scheme.surfaceContainerHighest,
                  alignment: Alignment.center,
                  child: Icon(Icons.photo_camera_outlined, size: 56, color: scheme.onSurfaceVariant),
                ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            place.title,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                        Chip(
                          label: Text(place.isVisited ? 'Посещено' : 'В планах'),
                          avatar: Icon(
                            place.isVisited ? Icons.check_circle_outline : Icons.flag_outlined,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      place.primaryDateLabel,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Координаты',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    SelectableText(
                      '${place.latitude.toStringAsFixed(6)}, ${place.longitude.toStringAsFixed(6)}',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Заметки',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      (place.notes ?? '').trim().isEmpty ? '—' : place.notes!.trim(),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _confirmDelete(context, place),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Удалить'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Place place) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить место?'),
        content: Text('«${place.title}» будет удалено без восстановления.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Удалить')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    await context.read<PlaceRepository>().delete(place.id);
    if (!context.mounted) return;
    await context.read<PlaceListProvider>().load();
    if (!context.mounted) return;
    context.pop();
  }
}
