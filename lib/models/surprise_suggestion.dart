class SurpriseSuggestion {
  const SurpriseSuggestion({
    required this.id,
    required this.excursionId,
    required this.title,
    required this.mood,
    required this.createdAt,
  });

  final String id;
  final String excursionId;
  final String title;
  final String mood;
  final DateTime createdAt;
}
