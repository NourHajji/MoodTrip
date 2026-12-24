class Booking {
  const Booking({
    required this.id,
    required this.excursionId,
    required this.excursionTitle,
    required this.numberOfPeople,
    required this.totalPrice,
    required this.createdAt,
    this.discountPercent = 0,
    this.originalPrice = 0,
  });

  final String id;
  final String excursionId;
  final String excursionTitle;
  final int numberOfPeople;
  final double totalPrice;
  final DateTime createdAt;
  final double discountPercent;
  final double originalPrice;
}
