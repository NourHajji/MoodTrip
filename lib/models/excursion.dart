class Excursion {
  const Excursion({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.mood,
    required this.price,
    required this.duration,
    required this.availablePlaces,
    required this.emoji,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String title;
  final String description;
  final String location;
  final String mood;
  final double price;
  final String duration;
  final int availablePlaces;
  final String emoji;
  final double? latitude;
  final double? longitude;
}
