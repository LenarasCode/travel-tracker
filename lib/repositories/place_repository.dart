import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:travel_tracker/models/place.dart';
import 'package:travel_tracker/models/place_draft.dart';

/// Доступ к таблице `places` и Storage `place-photos`.
class PlaceRepository {
  PlaceRepository(this._client);

  final SupabaseClient _client;

  static const _bucket = 'place-photos';

  Future<List<Place>> fetchAll() async {
    final rows = await _client
        .from('places')
        .select()
        .order('created_at', ascending: false);
    final list = rows as List<dynamic>;
    return list.map((e) => Place.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<Place?> getById(String id) async {
    final row = await _client.from('places').select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return Place.fromJson(Map<String, dynamic>.from(row));
  }

  Future<Place> create(PlaceDraft draft) async {
    final uid = _client.auth.currentUser!.id;
    final insert = {
      'user_id': uid,
      'title': draft.title.trim(),
      'notes': _emptyToNull(draft.notes),
      'visited_at': draft.visitedAt?.toUtc().toIso8601String(),
      'planned_for': draft.plannedFor?.toUtc().toIso8601String(),
      'latitude': draft.latitude,
      'longitude': draft.longitude,
      'photo_url': null,
      'is_visited': draft.isVisited,
    };

    final row = await _client.from('places').insert(insert).select().single();
    var place = Place.fromJson(Map<String, dynamic>.from(row));

    if (draft.imageBytes != null && draft.imageBytes!.isNotEmpty) {
      final ext = (draft.imageExtension ?? 'jpg').toLowerCase();
      final url = await _uploadPhoto(place.id, draft.imageBytes!, ext);
      final updated = await _client
          .from('places')
          .update({'photo_url': url})
          .eq('id', place.id)
          .select()
          .single();
      place = Place.fromJson(Map<String, dynamic>.from(updated));
    }

    return place;
  }

  Future<Place> update(String id, PlaceDraft draft) async {
    final patch = {
      'title': draft.title.trim(),
      'notes': _emptyToNull(draft.notes),
      'visited_at': draft.visitedAt?.toUtc().toIso8601String(),
      'planned_for': draft.plannedFor?.toUtc().toIso8601String(),
      'latitude': draft.latitude,
      'longitude': draft.longitude,
      'is_visited': draft.isVisited,
    };

    await _client.from('places').update(patch).eq('id', id);

    if (draft.imageBytes != null && draft.imageBytes!.isNotEmpty) {
      final ext = (draft.imageExtension ?? 'jpg').toLowerCase();
      final url = await _uploadPhoto(id, draft.imageBytes!, ext);
      await _client.from('places').update({'photo_url': url}).eq('id', id);
    }

    final row = await _client.from('places').select().eq('id', id).single();
    return Place.fromJson(Map<String, dynamic>.from(row));
  }

  Future<void> delete(String id) async {
    await _client.from('places').delete().eq('id', id);
  }

  Future<String> _uploadPhoto(String placeId, Uint8List bytes, String ext) async {
    final uid = _client.auth.currentUser!.id;
    final path = '$uid/$placeId.$ext';
    await _client.storage.from(_bucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: _contentType(ext),
          ),
        );
    return _client.storage.from(_bucket).getPublicUrl(path);
  }

  String? _emptyToNull(String? s) {
    if (s == null) return null;
    final t = s.trim();
    return t.isEmpty ? null : t;
  }

  String _contentType(String ext) {
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'jpg':
      case 'jpeg':
      default:
        return 'image/jpeg';
    }
  }
}
