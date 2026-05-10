import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:travel_tracker/models/cis_catalog.dart';

/// Загрузка встроенного JSON каталога (один раз в память).
class CisCatalogRepository {
  CisCatalogRoot? _cache;

  Future<CisCatalogRoot> load() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/data/cis_catalog.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;
    _cache = CisCatalogRoot.fromJson(map);
    return _cache!;
  }
}
