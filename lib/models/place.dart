import 'package:intl/intl.dart';

/// Модель места в трекере путешествий (слой данных / домена).
class Place {
  const Place({
    required this.id,
    required this.userId,
    required this.title,
    required this.latitude,
    required this.longitude,
    required this.isVisited,
    required this.createdAt,
    this.notes,
    this.visitedAt,
    this.plannedFor,
    this.photoUrl,
  });

  final String id;
  final String userId;
  final String title;
  final String? notes;
  final DateTime? visitedAt;
  final DateTime? plannedFor;
  final double latitude;
  final double longitude;
  final String? photoUrl;
  final bool isVisited;
  final DateTime createdAt;

  factory Place.fromJson(Map<String, dynamic> json) {
    DateTime? ts(String? key) {
      final v = json[key];
      if (v == null) return null;
      return DateTime.parse(v as String);
    }

    return Place(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      notes: json['notes'] as String?,
      visitedAt: ts('visited_at'),
      plannedFor: ts('planned_for'),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      photoUrl: json['photo_url'] as String?,
      isVisited: json['is_visited'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toInsertJson(String userId) {
    return {
      'user_id': userId,
      'title': title,
      'notes': notes,
      'visited_at': visitedAt?.toIso8601String(),
      'planned_for': plannedFor?.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'photo_url': photoUrl,
      'is_visited': isVisited,
    };
  }

  String get primaryDateLabel {
    final fmt = DateFormat.yMMMMd('ru');
    if (isVisited && visitedAt != null) return 'Был(а): ${fmt.format(visitedAt!.toLocal())}';
    if (!isVisited && plannedFor != null) {
      return 'План: ${fmt.format(plannedFor!.toLocal())}';
    }
    return isVisited ? 'Посещено' : 'В планах';
  }
}
