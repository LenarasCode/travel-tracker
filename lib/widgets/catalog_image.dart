import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Картинка каталога: локальный файл из `assets/images/` **или** URL из интернета.
/// Локальные пути в JSON: `assets/images/image_1.jpg` … (см. README в папке images).
class CatalogImage extends StatelessWidget {
  const CatalogImage({
    super.key,
    required this.path,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String path;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  bool get _isAsset => path.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final child = _isAsset ? _buildAsset(context, scheme) : _buildNetwork(context, scheme);

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }

  Widget _buildAsset(BuildContext context, ColorScheme scheme) {
    return Image.asset(
      path,
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (_, __, ___) => Container(
        height: height,
        width: width,
        color: scheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hide_image_outlined, color: scheme.onSurfaceVariant, size: 36),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Нет файла\n$path',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNetwork(BuildContext context, ColorScheme scheme) {
    return CachedNetworkImage(
      imageUrl: path,
      height: height,
      width: width,
      fit: fit,
      memCacheWidth: 1200,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (_, __) => Container(
        height: height,
        width: width,
        color: scheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2, color: scheme.primary),
        ),
      ),
      errorWidget: (_, __, ___) => Container(
        height: height,
        width: width,
        color: scheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Icon(Icons.wifi_off_rounded, color: scheme.onSurfaceVariant, size: 40),
      ),
    );
  }
}
