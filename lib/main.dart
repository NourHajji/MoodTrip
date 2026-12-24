import 'package:flutter/material.dart';

import 'data/demo_data.dart';
import 'models/booking.dart';
import 'models/excursion.dart';
import 'models/surprise_suggestion.dart';
import 'models/trip_idea.dart';
import 'screens/excursions_screen.dart';
import 'services/shake_service.dart';
import 'services/location_service.dart';
import 'services/surprise_service.dart';

void main() => runApp(const MoodTripApp());

class MoodTripApp extends StatelessWidget {
  const MoodTripApp({super.key});

  static const _ink = Color(0xFF153B3B);
  static const _teal = Color(0xFF0F766E);
  static const _coral = Color(0xFFE9785D);
  static const _sand = Color(0xFFFFF8F1);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MoodTrip',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _teal,
          brightness: Brightness.light,
          primary: _teal,
          secondary: _coral,
          surface: _sand,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: _sand,
        fontFamily: 'Arial',
        appBarTheme: const AppBarTheme(
          backgroundColor: _sand,
          foregroundColor: _ink,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: _ink,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        textTheme: const TextTheme(
          headlineSmall: TextStyle(color: _ink, fontWeight: FontWeight.w800),
          titleLarge: TextStyle(color: _ink, fontWeight: FontWeight.w800),
          titleMedium: TextStyle(color: _ink, fontWeight: FontWeight.w700),
          bodyLarge: TextStyle(color: Color(0xFF496060), height: 1.45),
          bodyMedium: TextStyle(color: Color(0xFF607373), height: 1.35),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFFE7EFEB)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFDCE9E4)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFDCE9E4)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _teal, width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: _teal,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 52),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      home: const MoodTripHome(),
    );
  }
}

class MoodTripHome extends StatefulWidget {
  const MoodTripHome({super.key});

  @override
  State<MoodTripHome> createState() => _MoodTripHomeState();
}

class _MoodTripHomeState extends State<MoodTripHome> {
  final shakeService = ShakeService();
  final locationService = LocationService();
  final surpriseService = SurpriseService(initialExcursions: demoExcursions);
  final bookings = <Booking>[];
  final suggestions = <SurpriseSuggestion>[];
  final ideas = <TripIdea>[];
  final remainingPlaces = <String, int>{};

  Excursion? surprise;
  String selectedMood = 'aventure';
  double budget = 50;
  int numberOfPeople = 1;
  String searchQuery = '';
  String sortMode = 'recommended';
  UserLocation? userLocation;
  ExcursionRecommendation? recommendation;
  bool isLocating = false;
  bool isRouletteSpinning = false;

  @override
  void initState() {
    super.initState();
    for (final excursion in demoExcursions) {
      remainingPlaces[excursion.id] = excursion.availablePlaces;
    }
    shakeService.start(_chooseSurprise);
  }

  void _chooseSurprise() {
    if (!mounted) return;
    try {
      final result = surpriseService.recommend(
        excursions: surpriseService.excursions,
        mood: selectedMood,
        budget: budget,
        numberOfPeople: numberOfPeople,
        previousExcursionIds: bookings.map((item) => item.excursionId).toSet(),
        availablePlaces: remainingPlaces,
        userLocation: userLocation,
      );
      if (!mounted) return;
      setState(() {
        recommendation = result;
        surprise = result.excursion;
        suggestions.insert(
          0,
          SurpriseSuggestion(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            excursionId: result.excursion.id,
            title: result.excursion.title,
            mood: selectedMood,
            createdAt: DateTime.now(),
          ),
        );
      });
    } on StateError catch (error) {
      if (mounted) setState(() => surprise = null);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    }
  }

  Future<void> _useLocation() async {
    setState(() => isLocating = true);
    try {
      final location = await locationService.getCurrentLocation();
      if (!mounted) return;
      setState(() {
        userLocation = location;
        isLocating = false;
        surprise = null;
        recommendation = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Position GPS activée.')),
      );
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() => isLocating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  Future<void> _spinFreeDestination() async {
    if (isRouletteSpinning) return;
    setState(() => isRouletteSpinning = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    try {
      final freeExcursion = surpriseService.chooseFreeRandom(
        numberOfPeople: numberOfPeople,
        availablePlaces: remainingPlaces,
      );
      setState(() {
        surprise = freeExcursion;
        recommendation = ExcursionRecommendation(
          excursion: freeExcursion,
          score: 100,
          reasons: const ['Destination gratuite', 'Choisie au hasard', 'Places disponibles'],
        );
        isRouletteSpinning = false;
      });
    } on StateError catch (error) {
      setState(() => isRouletteSpinning = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  void _addIdea(TripIdea idea) {
    setState(() => ideas.insert(0, idea));
  }

  void _updateIdea(TripIdea idea) {
    final index = ideas.indexWhere((item) => item.id == idea.id);
    if (index == -1) return;
    setState(() => ideas[index] = idea);
  }

  void _deleteIdea(String id) {
    setState(() => ideas.removeWhere((item) => item.id == id));
  }

  void _book(Excursion excursion, int numberOfPeople) {
    final placesLeft =
        remainingPlaces[excursion.id] ?? excursion.availablePlaces;
    if (numberOfPeople < 1 || numberOfPeople > placesLeft) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Il reste seulement $placesLeft place(s).')),
      );
      return;
    }
    final basePrice = excursion.price * numberOfPeople;
    final bookingNumber = bookings.length + 1;
    final hasLoyaltyDiscount = bookingNumber % 3 == 0;
    final discountPercent = hasLoyaltyDiscount ? 10.0 : 0.0;
    final totalPrice = basePrice * (1 - discountPercent / 100);

    setState(() {
      remainingPlaces[excursion.id] = placesLeft - numberOfPeople;
      surprise = null;
      recommendation = null;
      bookings.add(
        Booking(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          excursionId: excursion.id,
          excursionTitle: excursion.title,
          numberOfPeople: numberOfPeople,
          totalPrice: totalPrice,
          createdAt: DateTime.now(),
          discountPercent: discountPercent,
          originalPrice: basePrice,
        ),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(hasLoyaltyDiscount
            ? '3e tour : remise de 10 % ! ${basePrice.toStringAsFixed(2)} € → ${totalPrice.toStringAsFixed(2)} €.'
            : 'Réservation n°$bookingNumber enregistrée pour ${excursion.title}.'),
      ),
    );
  }

  @override
  void dispose() {
    shakeService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcursionsScreen(
      excursions: surpriseService.excursions,
      surprise: surprise,
      recommendation: recommendation,
      suggestions: suggestions,
      ideas: ideas,
      bookings: bookings,
      remainingPlaces: remainingPlaces,
      selectedMood: selectedMood,
      budget: budget,
      numberOfPeople: numberOfPeople,
      searchQuery: searchQuery,
      sortMode: sortMode,
      hasLocation: userLocation != null,
      isLocating: isLocating,
      isRouletteSpinning: isRouletteSpinning,
      onMoodChanged: (value) => setState(() {
        selectedMood = value;
        surprise = null;
        recommendation = null;
      }),
      onBudgetChanged: (value) => setState(() {
        budget = value;
        surprise = null;
        recommendation = null;
      }),
      onNumberOfPeopleChanged: (value) =>
          setState(() {
            numberOfPeople = value;
            surprise = null;
            recommendation = null;
          }),
      onSearchChanged: (value) => setState(() => searchQuery = value),
      onSortChanged: (value) => setState(() => sortMode = value),
      onUseLocation: _useLocation,
      onSpinFreeDestination: _spinFreeDestination,
      onSurprise: _chooseSurprise,
      onBook: _book,
      onAddIdea: _addIdea,
      onUpdateIdea: _updateIdea,
      onDeleteIdea: _deleteIdea,
    );
  }
}
