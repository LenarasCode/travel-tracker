import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_tracker/models/place.dart';
import 'package:travel_tracker/models/place_filter.dart';
import 'package:travel_tracker/repositories/place_repository.dart';

class PlaceListProvider extends ChangeNotifier {
  PlaceListProvider(this._repo) {
    _bootstrap();
  }

  final PlaceRepository _repo;

  static const _prefsKey = 'travel_tracker_place_filter';

  List<Place> _places = [];
  PlaceFilter _filter = PlaceFilter.all;
  bool loading = true;
  String? error;

  List<Place> get places => _places;

  PlaceFilter get filter => _filter;

  List<Place> get visiblePlaces {
    switch (_filter) {
      case PlaceFilter.all:
        return List.unmodifiable(_places);
      case PlaceFilter.visited:
        return _places.where((p) => p.isVisited).toList(growable: false);
      case PlaceFilter.planned:
        return _places.where((p) => !p.isVisited).toList(growable: false);
    }
  }

  Future<void> _bootstrap() async {
    await _restoreFilter();
    await load();
  }

  Future<void> _restoreFilter() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null) return;
    for (final f in PlaceFilter.values) {
      if (f.name == raw) {
        _filter = f;
        break;
      }
    }
    notifyListeners();
  }

  Future<void> setFilter(PlaceFilter value) async {
    _filter = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, value.name);
    notifyListeners();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      _places = await _repo.fetchAll();
      error = null;
    } catch (e) {
      error = e.toString();
      _places = [];
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> deletePlace(String id) async {
    await _repo.delete(id);
    _places.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}
