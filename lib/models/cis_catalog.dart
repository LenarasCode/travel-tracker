// Каталог стран СНГ: локальный JSON + изображения по URL из интернета.

class CisCatalogRoot {
  CisCatalogRoot({required this.countries});

  final List<CisCountry> countries;

  factory CisCatalogRoot.fromJson(Map<String, dynamic> json) {
    final list = json['countries'] as List<dynamic>? ?? [];
    return CisCatalogRoot(
      countries: list.map((e) => CisCountry.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
    );
  }

  CisCountry? countryById(String id) {
    for (final c in countries) {
      if (c.id == id) return c;
    }
    return null;
  }
}

class CisCountry {
  CisCountry({
    required this.id,
    required this.name,
    required this.flagEmoji,
    required this.overview,
    required this.facts,
    required this.heroImageUrl,
    required this.cities,
  });

  final String id;
  final String name;
  final String flagEmoji;
  final String overview;
  final List<String> facts;
  final String heroImageUrl;
  final List<CisCity> cities;

  factory CisCountry.fromJson(Map<String, dynamic> json) {
    final facts = (json['facts'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
    final cities = (json['cities'] as List<dynamic>? ?? [])
        .map((e) => CisCity.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return CisCountry(
      id: json['id'] as String,
      name: json['name'] as String,
      flagEmoji: json['flagEmoji'] as String? ?? '🏳️',
      overview: json['overview'] as String,
      facts: facts,
      heroImageUrl: json['heroImageUrl'] as String,
      cities: cities,
    );
  }

  CisCity? cityById(String cityId) {
    for (final city in cities) {
      if (city.id == cityId) return city;
    }
    return null;
  }
}

class CisCity {
  CisCity({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.description,
    required this.coverImageUrl,
    required this.attractions,
  });

  final String id;
  final String name;
  final String subtitle;
  final String description;
  final String coverImageUrl;
  final List<CisAttraction> attractions;

  factory CisCity.fromJson(Map<String, dynamic> json) {
    final attr = (json['attractions'] as List<dynamic>? ?? [])
        .map((e) => CisAttraction.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return CisCity(
      id: json['id'] as String,
      name: json['name'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      description: json['description'] as String,
      coverImageUrl: json['coverImageUrl'] as String,
      attractions: attr,
    );
  }

  CisAttraction? attractionById(String id) {
    for (final a in attractions) {
      if (a.id == id) return a;
    }
    return null;
  }
}

class CisAttraction {
  CisAttraction({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.tips,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String tagline;
  final String description;
  final List<String> tips;
  final String imageUrl;
  final double latitude;
  final double longitude;

  factory CisAttraction.fromJson(Map<String, dynamic> json) {
    final tips = (json['tips'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
    return CisAttraction(
      id: json['id'] as String,
      name: json['name'] as String,
      tagline: json['tagline'] as String? ?? '',
      description: json['description'] as String,
      tips: tips,
      imageUrl: json['imageUrl'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}
