import 'dart:typed_data';

/// Данные формы создания / редактирования места.
class PlaceDraft {
  const PlaceDraft({
    required this.title,
    required this.latitude,
    required this.longitude,
    required this.isVisited,
    this.notes,
    this.visitedAt,
    this.plannedFor,
    this.imageBytes,
    this.imageExtension,
  });

  final String title;
  final String? notes;
  final bool isVisited;
  final DateTime? visitedAt;
  final DateTime? plannedFor;
  final double latitude;
  final double longitude;
  final Uint8List? imageBytes;
  final String? imageExtension;
}
