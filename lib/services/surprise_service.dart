import 'dart:math';

import '../models/excursion.dart';
import 'location_service.dart';

class ExcursionRecommendation {
  const ExcursionRecommendation({
    required this.excursion,
    required this.score,
    required this.reasons,
    this.distanceKm,
  });

  final Excursion excursion;
  final int score;
  final List<String> reasons;
  final double? distanceKm;
}

class SurpriseService {
  SurpriseService({List<Excursion> initialExcursions = const []})
      : _excursions = [...initialExcursions];

  final _random = Random();
  final List<Excursion> _excursions;

  List<Excursion> get excursions => List.unmodifiable(_excursions);

  Excursion create(Excursion excursion) {
    final created = Excursion(
      id: 'exc-${DateTime.now().microsecondsSinceEpoch}',
      title: excursion.title,
      description: excursion.description,
      location: excursion.location,
      mood: excursion.mood,
      price: excursion.price,
      duration: excursion.duration,
      availablePlaces: excursion.availablePlaces,
      emoji: excursion.emoji,
      latitude: excursion.latitude,
      longitude: excursion.longitude,
    );
    _excursions.add(created);
    return created;
  }

  bool update(Excursion excursion) {
    final index = _excursions.indexWhere((item) => item.id == excursion.id);
    if (index == -1) return false;
    _excursions[index] = excursion;
    return true;
  }

  bool delete(String id) {
    final index = _excursions.indexWhere((item) => item.id == id);
    if (index == -1) return false;
    _excursions.removeAt(index);
    return true;
  }

  ExcursionRecommendation recommend({
    required List<Excursion> excursions,
    required String mood,
    required double budget,
    required int numberOfPeople,
    Set<String> previousExcursionIds = const {},
    Map<String, int> availablePlaces = const {},
    UserLocation? userLocation,
  }) {
    if (numberOfPeople < 1) {
      throw StateError('Le nombre de participants doit être supérieur à 0.');
    }

    final normalizedMood = mood.trim().toLowerCase();
    final candidates = excursions.where((item) {
      final places = availablePlaces[item.id] ?? item.availablePlaces;
      return item.mood.trim().toLowerCase() == normalizedMood &&
          item.price <= budget + 0.01 &&
          places >= numberOfPeople;
    }).map((item) {
      final places = availablePlaces[item.id] ?? item.availablePlaces;
      var score = 40;
      final reasons = <String>['Mood « ${item.mood} » compatible'];

      final budgetRatio = budget <= 0 ? 0 : item.price / budget;
      score += max(5, (25 * (1 - budgetRatio)).round());
      reasons.add('Budget respecté (${item.price.toStringAsFixed(0)} €)');

      if (places >= numberOfPeople + 5) {
        score += 20;
        reasons.add('$places places disponibles');
      } else {
        score += 12;
        reasons.add('$places places disponibles');
      }

      double? distanceKm;
      if (userLocation != null &&
          item.latitude != null &&
          item.longitude != null) {
        distanceKm = _distanceInKm(
          userLocation.latitude,
          userLocation.longitude,
          item.latitude!,
          item.longitude!,
        );
        score += max(1, (20 * (1 - min(distanceKm, 100) / 100)).round());
        reasons.add('${distanceKm.toStringAsFixed(1)} km de ta position');
      } else {
        reasons.add('Distance GPS non disponible');
      }

      if (!previousExcursionIds.contains(item.id)) {
        score += 10;
        reasons.add('Nouvelle expérience pour toi');
      } else {
        score -= 5;
        reasons.add('Déjà visitée');
      }

      return ExcursionRecommendation(
        excursion: item,
        score: score,
        reasons: reasons,
        distanceKm: distanceKm,
      );
    }).toList();

    if (candidates.isEmpty) {
      throw StateError(
          'Aucune excursion ne respecte le mood, le budget et les places demandées.');
    }

    candidates.sort((a, b) => b.score.compareTo(a.score));
    final bestScore = candidates.first.score;
    final best = candidates.where((item) => item.score == bestScore).toList();
    return best[_random.nextInt(best.length)];
  }

  Excursion choose({
    required List<Excursion> excursions,
    required String mood,
    required double budget,
    required int numberOfPeople,
    Map<String, int> availablePlaces = const {},
  }) {
    return recommend(
      excursions: excursions,
      mood: mood,
      budget: budget,
      numberOfPeople: numberOfPeople,
      availablePlaces: availablePlaces,
    ).excursion;
  }

  double _distanceInKm(
      double latitude1, double longitude1, double latitude2, double longitude2) {
    const earthRadius = 6371.0;
    final dLat = _toRadians(latitude2 - latitude1);
    final dLon = _toRadians(longitude2 - longitude1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(latitude1)) *
            cos(_toRadians(latitude2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    return earthRadius * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _toRadians(double degrees) => degrees * pi / 180;

  Excursion chooseFreeRandom({
    required int numberOfPeople,
    Map<String, int> availablePlaces = const {},
  }) {
    final free = _excursions.where((item) {
      final places = availablePlaces[item.id] ?? item.availablePlaces;
      return item.price <= 0.01 && places >= numberOfPeople;
    }).toList();

    if (free.isEmpty) {
      throw StateError(
          'Aucune destination gratuite ne possède assez de places disponibles.');
    }
    return free[_random.nextInt(free.length)];
  }
}
