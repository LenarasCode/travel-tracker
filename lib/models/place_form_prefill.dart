/// Параметры предзаполнения формы «Новое место» (например, из путеводителя СНГ).
class PlaceFormPrefill {
  const PlaceFormPrefill({
    this.title,
    this.notes,
    this.latitude,
    this.longitude,
    this.asPlanned = true,
    this.suggestedPlannedDate,
  });

  final String? title;
  final String? notes;
  final double? latitude;
  final double? longitude;

  /// Если true — пункт добавляется как запланированный визит.
  final bool asPlanned;
  final DateTime? suggestedPlannedDate;
}
