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
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Маршрут'),
        actions: [
          IconButton(
            tooltip: 'Редактировать',
            onPressed: () => context.push('/place/$placeId/edit'),
            icon: const Icon(Icons.edit_rounded),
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
                    FilledButton(onPressed: () => context.pop(), child: const Text('Назад')),
                  ],
                ),
              ),
            );
          }

          final scheme = Theme.of(context).colorScheme;
          final notes = (place.notes ?? '').trim();

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SizedBox(
                      height: 280,
                      width: double.infinity,
                      child: _DetailHero(photoUrl: place.photoUrl),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        height: 120,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              scheme.surface.withValues(alpha: 0.2),
                              scheme.surface,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            place.title,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _StatusChip(place: place),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded, size: 18, color: scheme.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            place.primaryDateLabel,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    _SectionTitle(icon: Icons.article_rounded, title: 'О городе и впечатления'),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
                      ),
                      child: Text(
                        notes.isEmpty ? 'Добавьте текст о месте — атмосфера, аромат улиц, любимые точки на карте.' : notes,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55),
                      ),
                    ),
                    const SizedBox(height: 22),
                    _SectionTitle(icon: Icons.pin_drop_rounded, title: 'Координаты на карте'),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
                        color: scheme.primaryContainer.withValues(alpha: 0.28),
                      ),
                      child: SelectableText(
                        '${place.latitude.toStringAsFixed(6)}, ${place.longitude.toStringAsFixed(6)}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontFeatures: const [FontFeature.tabularFigures()],
                              letterSpacing: 0.2,
                            ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    FilledButton.tonalIcon(
                      onPressed: () => context.push('/map'),
                      icon: const Icon(Icons.map_rounded),
                      label: const Text('Показать на карте'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => _confirmDelete(context, place),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Удалить место'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: scheme.error,
                      ),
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

class _DetailHero extends StatelessWidget {
  const _DetailHero({this.photoUrl});

  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (photoUrl == null || photoUrl!.isEmpty) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scheme.primaryContainer,
              scheme.surfaceContainerHighest,
              scheme.secondaryContainer.withValues(alpha: 0.5),
            ],
          ),
        ),
        child: Center(child: Icon(Icons.photo_camera_rounded, size: 56, color: scheme.primary.withValues(alpha: 0.45))),
      );
    }
    return Image.network(
      photoUrl!,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      errorBuilder: (_, __, ___) => ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: Icon(Icons.broken_image_rounded, color: scheme.onSurfaceVariant, size: 48),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 22, color: scheme.primary),
        const SizedBox(width: 10),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visited = place.isVisited;
    final bg = visited ? scheme.primaryContainer : scheme.tertiaryContainer;
    final fg = visited ? scheme.onPrimaryContainer : scheme.onTertiaryContainer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: scheme.outline.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(visited ? Icons.verified_rounded : Icons.flag_rounded, size: 18, color: fg),
          const SizedBox(width: 6),
          Text(
            visited ? 'Посещено' : 'План визита',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
