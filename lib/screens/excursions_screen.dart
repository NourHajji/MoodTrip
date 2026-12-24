import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/excursion.dart';
import '../models/surprise_suggestion.dart';
import '../models/trip_idea.dart';
import '../services/export_service.dart';
import '../services/surprise_service.dart';

String _searchable(String value) {
  return value.toLowerCase()
      .replaceAll('\u00e0', 'a')
      .replaceAll('\u00e2', 'a')
      .replaceAll('\u00e9', 'e')
      .replaceAll('\u00e8', 'e')
      .replaceAll('\u00ea', 'e')
      .replaceAll('\u00ee', 'i')
      .replaceAll('\u00f4', 'o')
      .replaceAll('\u00f9', 'u');
}

Future<void> showExcursionForm(
  BuildContext context, {
  Excursion? initial,
  required ValueChanged<Excursion> onSubmit,
}) async {
  final title = TextEditingController(text: initial?.title ?? '');
  final description = TextEditingController(text: initial?.description ?? '');
  final location = TextEditingController(text: initial?.location ?? '');
  final price = TextEditingController(text: initial?.price.toString() ?? '');
  final duration = TextEditingController(text: initial?.duration ?? '');
  final places =
      TextEditingController(text: initial?.availablePlaces.toString() ?? '10');
  var mood = initial?.mood ?? 'aventure';

  final result = await showDialog<Excursion>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: Text(initial == null
            ? 'Ajouter une excursion'
            : 'Modifier l\'excursion'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'Titre')),
              TextField(
                  controller: description,
                  decoration: const InputDecoration(labelText: 'Description')),
              TextField(
                  controller: location,
                  decoration: const InputDecoration(labelText: 'Lieu')),
              TextField(
                  controller: price,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Prix (€)')),
              TextField(
                  controller: duration,
                  decoration: const InputDecoration(labelText: 'Durée')),
              TextField(
                  controller: places,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Places disponibles')),
              DropdownButtonFormField<String>(
                value: mood,
                decoration: const InputDecoration(labelText: 'Mood'),
                items: const ['aventure', 'détente', 'culture', 'fête']
                    .map((value) =>
                        DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                onChanged: (value) =>
                    setDialogState(() => mood = value ?? mood),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () {
              final parsedPrice =
                  double.tryParse(price.text.replaceAll(',', '.'));
              final parsedPlaces = int.tryParse(places.text);
              if (title.text.trim().isEmpty ||
                  description.text.trim().isEmpty ||
                  location.text.trim().isEmpty ||
                  duration.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Remplis tous les champs obligatoires.')));
                return;
              }
              if (parsedPrice == null || parsedPrice <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Le prix doit être supérieur à 0.')));
                return;
              }
              if (parsedPlaces == null || parsedPlaces < 1) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content:
                        Text('Le nombre de places doit être supérieur à 0.')));
                return;
              }
              Navigator.pop(
                context,
                Excursion(
                  id: initial?.id ?? '',
                  title: title.text.trim(),
                  description: description.text.trim(),
                  location: location.text.trim(),
                  mood: mood,
                  price: parsedPrice,
                  duration: duration.text.trim(),
                  availablePlaces: parsedPlaces,
                  emoji: initial?.emoji ?? '🧭',
                ),
              );
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    ),
  );

  title.dispose();
  description.dispose();
  location.dispose();
  price.dispose();
  duration.dispose();
  places.dispose();
  if (result != null) onSubmit(result);
}

Future<void> showIdeaForm(
  BuildContext context, {
  TripIdea? initial,
  required ValueChanged<TripIdea> onSubmit,
}) async {
  final title = TextEditingController(text: initial?.title ?? '');
  final destination = TextEditingController(text: initial?.destination ?? '');
  final note = TextEditingController(text: initial?.note ?? '');
  var mood = initial?.mood ?? 'aventure';

  final result = await showDialog<TripIdea>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: Text(initial == null ? 'Ajouter une idée' : 'Modifier mon idée'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: title,
                  decoration:
                      const InputDecoration(labelText: 'Nom de l’idée')),
              TextField(
                  controller: destination,
                  decoration: const InputDecoration(
                      labelText: 'Destination souhaitée')),
              TextField(
                  controller: note,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'Décris ton idée')),
              DropdownButtonFormField<String>(
                value: mood,
                decoration: const InputDecoration(labelText: 'Ambiance'),
                items: const ['aventure', 'détente', 'culture', 'fête']
                    .map((value) =>
                        DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                onChanged: (value) =>
                    setDialogState(() => mood = value ?? mood),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () {
              final cleanTitle = title.text.trim();
              final cleanDestination = destination.text.trim();
              final cleanNote = note.text.trim();
              if (!_isValidLabel(cleanTitle) ||
                  !_isValidLabel(cleanDestination)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text(
                          'Titre et destination : lettres uniquement, 2 caractères minimum.')),
                );
                return;
              }
              if (cleanNote.isNotEmpty && !_isValidNote(cleanNote)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('La note doit contenir un texte valide.')),
                );
                return;
              }
              Navigator.pop(
                  context,
                  TripIdea(
                    id: initial?.id ??
                        DateTime.now().microsecondsSinceEpoch.toString(),
                    title: cleanTitle,
                    destination: cleanDestination,
                    note: cleanNote,
                    mood: mood,
                  ));
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    ),
  );

  title.dispose();
  destination.dispose();
  note.dispose();
  if (result != null) onSubmit(result);
}

bool _isValidLabel(String value) {
  return RegExp(r"^[A-Za-z\u00C0-\u017F]+(?:[ '\-][A-Za-z\u00C0-\u017F]+)*$")
          .hasMatch(value) &&
      value.length >= 2;
}

bool _isValidNote(String value) {
  return RegExp(
          r"^[A-Za-z0-9\u00C0-\u017F]+(?:[ .,!?;:'\-][A-Za-z0-9\u00C0-\u017F]+)*$")
      .hasMatch(value);
}

class ExcursionsScreen extends StatelessWidget {
  const ExcursionsScreen({
    super.key,
    required this.excursions,
    required this.surprise,
    required this.recommendation,
    required this.suggestions,
    required this.ideas,
    required this.bookings,
    required this.remainingPlaces,
    required this.selectedMood,
    required this.budget,
    required this.numberOfPeople,
    required this.searchQuery,
    required this.sortMode,
    required this.hasLocation,
    required this.isLocating,
    required this.isRouletteSpinning,
    required this.onMoodChanged,
    required this.onBudgetChanged,
    required this.onNumberOfPeopleChanged,
    required this.onSearchChanged,
    required this.onSortChanged,
    required this.onUseLocation,
    required this.onSpinFreeDestination,
    required this.onSurprise,
    required this.onBook,
    required this.onAddIdea,
    required this.onUpdateIdea,
    required this.onDeleteIdea,
  });

  final List<Excursion> excursions;
  final Excursion? surprise;
  final ExcursionRecommendation? recommendation;
  final List<SurpriseSuggestion> suggestions;
  final List<TripIdea> ideas;
  final List<Booking> bookings;
  final Map<String, int> remainingPlaces;
  final String selectedMood;
  final double budget;
  final int numberOfPeople;
  final String searchQuery;
  final String sortMode;
  final bool hasLocation;
  final bool isLocating;
  final bool isRouletteSpinning;
  final ValueChanged<String> onMoodChanged;
  final ValueChanged<double> onBudgetChanged;
  final ValueChanged<int> onNumberOfPeopleChanged;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSortChanged;
  final VoidCallback onUseLocation;
  final VoidCallback onSpinFreeDestination;
  final VoidCallback onSurprise;
  final void Function(Excursion, int) onBook;
  final ValueChanged<TripIdea> onAddIdea;
  final ValueChanged<TripIdea> onUpdateIdea;
  final ValueChanged<String> onDeleteIdea;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('MoodTrip'),
              Text('Des expériences selon ton mood',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF718181))),
            ],
          ),
          bottom: const TabBar(
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: [
                Tab(text: 'Explorer', icon: Icon(Icons.explore_outlined)),
                Tab(text: 'Surprise', icon: Icon(Icons.auto_awesome)),
                Tab(text: 'Historique', icon: Icon(Icons.history)),
              ]),
        ),
        body: TabBarView(children: [
          _ExcursionList(
            excursions: excursions,
            remainingPlaces: remainingPlaces,
            searchQuery: searchQuery,
            sortMode: sortMode,
            onSearchChanged: onSearchChanged,
            onSortChanged: onSortChanged,
            onBook: onBook,
          ),
          _SurpriseTab(
            surprise: surprise,
            recommendation: recommendation,
            selectedMood: selectedMood,
            budget: budget,
            numberOfPeople: numberOfPeople,
            hasLocation: hasLocation,
            isLocating: isLocating,
            isRouletteSpinning: isRouletteSpinning,
            remainingPlaces: remainingPlaces,
            onMoodChanged: onMoodChanged,
            onBudgetChanged: onBudgetChanged,
            onNumberOfPeopleChanged: onNumberOfPeopleChanged,
            onUseLocation: onUseLocation,
            onSpinFreeDestination: onSpinFreeDestination,
            onSurprise: onSurprise,
            onBook: onBook,
          ),
          _HistoryTab(
            suggestions: suggestions,
            bookings: bookings,
            ideas: ideas,
            onAddIdea: onAddIdea,
            onUpdateIdea: onUpdateIdea,
            onDeleteIdea: onDeleteIdea,
          ),
        ]),
      ),
    );
  }
}

class _ExcursionList extends StatelessWidget {
  const _ExcursionList({
    required this.excursions,
    required this.remainingPlaces,
    required this.searchQuery,
    required this.sortMode,
    required this.onSearchChanged,
    required this.onSortChanged,
    required this.onBook,
  });

  final List<Excursion> excursions;
  final Map<String, int> remainingPlaces;
  final String searchQuery;
  final String sortMode;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSortChanged;
  final void Function(Excursion, int) onBook;

  void _showDetails(BuildContext context, Excursion item) {
    final places = remainingPlaces[item.id] ?? item.availablePlaces;
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${item.emoji} ${item.title}',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(item.description),
              const SizedBox(height: 12),
              Text(
                  '${item.location} • ${item.duration} • ${item.price.toStringAsFixed(0)} €'),
              Text('$places place(s) disponible(s)'),
            ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchable(searchQuery.trim());
    final visibleExcursions = excursions.where((item) {
      return query.isEmpty ||
          _searchable(item.title).contains(query) ||
          _searchable(item.location).contains(query) ||
          _searchable(item.mood).contains(query);
    }).toList();
    if (sortMode == 'price_asc') {
      visibleExcursions.sort((a, b) => a.price.compareTo(b.price));
    } else if (sortMode == 'places_desc') {
      visibleExcursions.sort((a, b) =>
          (remainingPlaces[b.id] ?? b.availablePlaces)
              .compareTo(remainingPlaces[a.id] ?? a.availablePlaces));
    } else if (sortMode == 'title') {
      visibleExcursions.sort((a, b) => a.title.compareTo(b.title));
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: onSearchChanged,
                  decoration: const InputDecoration(
                    labelText: 'Rechercher une excursion',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: sortMode,
                items: const [
                  DropdownMenuItem(value: 'recommended', child: Text('Conseillé')),
                  DropdownMenuItem(value: 'price_asc', child: Text('Prix ↑')),
                  DropdownMenuItem(value: 'places_desc', child: Text('Places ↓')),
                  DropdownMenuItem(value: 'title', child: Text('Nom A-Z')),
                ],
                onChanged: (value) {
                  if (value != null) onSortChanged(value);
                },
              ),
            ],
          ),
        ),
        if (visibleExcursions.isEmpty)
          const Expanded(child: Center(child: Text('Aucune excursion trouvée.')))
        else
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
              itemCount: visibleExcursions.length,
              itemBuilder: (context, index) {
                final item = visibleExcursions[index];
                final places = remainingPlaces[item.id] ?? item.availablePlaces;
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => _showDetails(context, item),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Text(item.emoji, style: const TextStyle(fontSize: 28)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.title, style: Theme.of(context).textTheme.titleMedium),
                                const SizedBox(height: 5),
                                Text(item.location, style: Theme.of(context).textTheme.bodyMedium),
                                const SizedBox(height: 8),
                                Text('${item.price.toStringAsFixed(0)} € • $places places', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
    /*
    if (excursions.isEmpty) {
      return const Center(child: Text('Aucune excursion pour le moment.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 100),
      itemCount: excursions.length,
      itemBuilder: (context, index) {
        final item = excursions[index];
        final places = remainingPlaces[item.id] ?? item.availablePlaces;
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => _showDetails(context, item),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child:
                        Text(item.emoji, style: const TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title,
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 5),
                        Text(item.location,
                            style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 8),
                        Text(
                            '${item.price.toStringAsFixed(0)} €  •  $places places',
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    */
  }
}

class _SurpriseTab extends StatelessWidget {
  const _SurpriseTab(
      {required this.surprise,
      required this.recommendation,
      required this.selectedMood,
      required this.budget,
      required this.numberOfPeople,
      required this.hasLocation,
      required this.isLocating,
      required this.isRouletteSpinning,
      required this.remainingPlaces,
      required this.onMoodChanged,
      required this.onBudgetChanged,
      required this.onNumberOfPeopleChanged,
      required this.onUseLocation,
      required this.onSpinFreeDestination,
      required this.onSurprise,
      required this.onBook});
  final Excursion? surprise;
  final ExcursionRecommendation? recommendation;
  final String selectedMood;
  final double budget;
  final int numberOfPeople;
  final bool hasLocation;
  final bool isLocating;
  final bool isRouletteSpinning;
  final Map<String, int> remainingPlaces;
  final ValueChanged<String> onMoodChanged;
  final ValueChanged<double> onBudgetChanged;
  final ValueChanged<int> onNumberOfPeopleChanged;
  final VoidCallback onUseLocation;
  final VoidCallback onSpinFreeDestination;
  final VoidCallback onSurprise;
  final void Function(Excursion, int) onBook;

  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.fromLTRB(16, 22, 16, 100), children: [
        Text('Laisse ton humeur\nchoisir ton escapade.',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontSize: 28, height: 1.1)),
        const SizedBox(height: 8),
        Text(
            'Sélectionne une ambiance et un budget. MoodTrip te propose une expérience faite pour toi.',
            style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 20),
        DropdownButtonFormField<String>(
            value: selectedMood,
            decoration: const InputDecoration(
                labelText: 'Ton mood', border: OutlineInputBorder()),
            items: const ['aventure', 'détente', 'culture', 'fête']
                .map((mood) => DropdownMenuItem(value: mood, child: Text(mood)))
                .toList(),
            onChanged: (value) {
              if (value != null) onMoodChanged(value);
            }),
        const SizedBox(height: 12),
        Text('Budget maximum : ${budget.toStringAsFixed(0)} €'),
        Slider(
            value: budget,
            min: 10,
            max: 100,
            divisions: 9,
            label: '${budget.toStringAsFixed(0)} €',
            onChanged: onBudgetChanged),
        DropdownButtonFormField<int>(
          value: numberOfPeople,
          decoration:
              const InputDecoration(labelText: 'Nombre de participants'),
          items: List.generate(
              20,
              (index) => DropdownMenuItem(
                  value: index + 1, child: Text('${index + 1} personne(s)'))),
          onChanged: (value) {
            if (value != null) onNumberOfPeopleChanged(value);
          },
        ),
        const SizedBox(height: 12),
        Text(
            'La surprise doit avoir au moins $numberOfPeople place(s) libre(s).'),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: isLocating ? null : onUseLocation,
          icon: isLocating
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(hasLocation ? Icons.location_on : Icons.location_searching),
          label: Text(isLocating
              ? 'Localisation en cours...'
              : hasLocation
                  ? 'Position GPS activée'
                  : 'Utiliser ma position GPS'),
        ),
        FilledButton.icon(
            onPressed: onSurprise,
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Me surprendre')),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: isRouletteSpinning ? null : onSpinFreeDestination,
          icon: AnimatedRotation(
            turns: isRouletteSpinning ? 3 : 0,
            duration: const Duration(seconds: 2),
            child: const Icon(Icons.casino_outlined),
          ),
          label: Text(isRouletteSpinning
              ? 'La roulette tourne...'
              : 'Roulette : destination gratuite'),
        ),
        if (surprise != null)
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ta suggestion du moment',
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.secondary,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 10),
                        Text('${surprise!.emoji}  ${surprise!.title}',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                        Text('${surprise!.location}  •  ${surprise!.duration}'),
                        const SizedBox(height: 8),
                        Text(surprise!.description),
                        if (recommendation != null) ...[
                          const SizedBox(height: 12),
                          Text('Pourquoi cette recommandation ?',
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          ...recommendation!.reasons.map((reason) => Text('• $reason')),
                          const SizedBox(height: 4),
                          Text('Score de compatibilité : ${recommendation!.score}/100',
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold)),
                        ],
                        const SizedBox(height: 14),
                        SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                                onPressed: () =>
                                    onBook(surprise!, numberOfPeople),
                                child: const Text('Réserver cette excursion'))),
                      ]))),
      ]);
}

class _StatisticsCard extends StatelessWidget {
  const _StatisticsCard({required this.bookings});

  final List<Booking> bookings;

  @override
  Widget build(BuildContext context) {
    final totalPeople =
        bookings.fold<int>(0, (sum, item) => sum + item.numberOfPeople);
    final totalSpent =
        bookings.fold<double>(0, (sum, item) => sum + item.totalPrice);
    final discounts =
        bookings.where((item) => item.discountPercent > 0).length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Statistiques', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('${bookings.length} réservation(s) • $totalPeople participant(s)'),
            Text('Total dépensé : ${totalSpent.toStringAsFixed(2)} €'),
            Text('Remises fidélité : $discounts'),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                final downloaded = await exportBookingsPdf(bookings);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(downloaded
                            ? 'PDF téléchargé dans le dossier Téléchargements.'
                            : 'Export PDF indisponible sur cet appareil.')),
                  );
                }
              },
              icon: const Icon(Icons.download_outlined),
              label: const Text('Exporter les réservations'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({
    required this.suggestions,
    required this.bookings,
    required this.ideas,
    required this.onAddIdea,
    required this.onUpdateIdea,
    required this.onDeleteIdea,
  });
  final List<SurpriseSuggestion> suggestions;
  final List<Booking> bookings;
  final List<TripIdea> ideas;
  final ValueChanged<TripIdea> onAddIdea;
  final ValueChanged<TripIdea> onUpdateIdea;
  final ValueChanged<String> onDeleteIdea;

  Future<void> _confirmDeleteIdea(BuildContext context, TripIdea idea) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cette idée ?'),
        content:
            Text('« ${idea.title} » sera retirée de ta liste personnelle.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed == true) onDeleteIdea(idea.id);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 100),
        children: [
          _StatisticsCard(bookings: bookings),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tes prochaines envies',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    const Text(
                        'Garde une idée pour une prochaine sortie. Ici, tu peux modifier ou supprimer uniquement tes propres idées.'),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: () =>
                          showIdeaForm(context, onSubmit: onAddIdea),
                      icon: const Icon(Icons.add),
                      label: const Text('Ajouter une idée'),
                    ),
                  ]),
            ),
          ),
          if (ideas.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Mes idées', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            ...ideas.map((idea) => Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          Theme.of(context).colorScheme.secondaryContainer,
                      child: const Icon(Icons.lightbulb_outline),
                    ),
                    title: Text(idea.title),
                    subtitle: Text(
                        '${idea.destination}\n${idea.note.isEmpty ? 'Aucune note' : idea.note}'),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) {
                        if (action == 'edit')
                          showIdeaForm(context,
                              initial: idea, onSubmit: onUpdateIdea);
                        if (action == 'delete')
                          _confirmDeleteIdea(context, idea);
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                            value: 'edit', child: Text('Modifier mon idée')),
                        PopupMenuItem(
                            value: 'delete', child: Text('Supprimer mon idée')),
                      ],
                    ),
                  ),
                )),
          ],
          if (suggestions.isNotEmpty)
            const Text('Suggestions surprises',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ...suggestions.map((item) => ListTile(
              leading: const Icon(Icons.casino),
              title: Text(item.title),
              subtitle: Text('Mood : ${item.mood}'))),
          if (bookings.isNotEmpty)
            const Text('Réservations',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ...bookings.map((item) => ListTile(
              leading: const Icon(Icons.confirmation_number),
              title: Text(item.excursionTitle),
              subtitle: Text(
                  item.discountPercent > 0
                      ? '${item.numberOfPeople} personne(s) • ${item.originalPrice.toStringAsFixed(0)} € - 10 % = ${item.totalPrice.toStringAsFixed(0)} €'
                      : '${item.numberOfPeople} personne(s) • ${item.totalPrice.toStringAsFixed(0)} €'))),
        ]);
  }
}
