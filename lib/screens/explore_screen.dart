import 'package:flutter/material.dart';

import '../models/animal.dart';
import '../services/animal_service.dart';
import '../services/map_service.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import '../widgets/page_intro.dart';
import '../animal_card.dart';
import '../animal_details_screen.dart';

/// 02 — Explore Screen : grille d'animaux avec filtres espèce, âge, sexe et favoris.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.animalService,
    this.initialCategory = 'All',
    this.initialQuery = '',
  });

  final AnimalService animalService;
  final String initialCategory;
  final String initialQuery;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late final TextEditingController _searchController;
  late String _selectedSpecies;
  String _selectedAgeGroup = 'Tous';
  String _selectedGender = 'Tous';
  bool _onlyFavorites = false;

  @override
  void initState() {
    super.initState();
    _selectedSpecies = widget.initialCategory;
    _searchController = TextEditingController(text: widget.initialQuery);
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategory != oldWidget.initialCategory) {
      _selectedSpecies = widget.initialCategory;
    }
    if (widget.initialQuery != oldWidget.initialQuery) {
      _searchController.text = widget.initialQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Animal> _filteredAnimals() {
    final query = _searchController.text.trim().toLowerCase();
    return widget.animalService.animals.where((animal) {
      if (_selectedSpecies != 'All' && animal.species != _selectedSpecies) {
        return false;
      }
      if (_selectedAgeGroup != 'Tous' && animal.ageGroup != _selectedAgeGroup) {
        return false;
      }
      if (_selectedGender != 'Tous' && animal.gender != _selectedGender) {
        return false;
      }
      if (_onlyFavorites && !animal.isFavorite) {
        return false;
      }
      if (query.isNotEmpty) {
        final matchName = animal.name.toLowerCase().contains(query);
        final matchBreed = animal.breed.toLowerCase().contains(query);
        final matchLocation = animal.location.toLowerCase().contains(query);
        return matchName || matchBreed || matchLocation;
      }
      return true;
    }).toList();
  }

  void _openDetails(Animal animal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AnimalDetailsScreen(
          animal: animal,
          animalService: widget.animalService,
        ),
      ),
    );
  }

  Future<void> _toggleFavorite(Animal animal) async {
    final added = await widget.animalService.toggleFavorite(animal.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? '${animal.name} ajouté aux favoris'
                : '${animal.name} retiré des favoris',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _showContextActions(Animal animal) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.pets, color: AppTheme.warmBrown),
              title: Text('Ouvrir la fiche de ${animal.name}'),
              onTap: () {
                Navigator.pop(context);
                _openDetails(animal);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.map_outlined,
                color: AppTheme.sageGreen,
              ),
              title: const Text('Localiser le refuge sur Google Maps'),
              onTap: () {
                Navigator.pop(context);
                MapService.openLocationInMaps(animal.location);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: const Text('Partager cet animal'),
              onTap: () {
                Navigator.pop(context);
                ShareService.shareAnimal(animal);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredAnimals();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: PageIntro(
                        eyebrow: 'Adoption responsable',
                        title: 'Explorer les animaux',
                        subtitle: 'Trouvez le compagnon qui vous correspond.',
                      ),
                    ),
                    Text(
                      '${filtered.length} résultat(s)',
                      style: const TextStyle(
                        color: AppTheme.mutedText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Recherche par nom
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Rechercher par nom, race ou ville...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),

                // Filtres par espèce + favoris
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final species in ['All', 'Dogs', 'Cats', 'Others'])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(species),
                            selected: _selectedSpecies == species,
                            onSelected: (_) {
                              setState(() => _selectedSpecies = species);
                            },
                          ),
                        ),
                      FilterChip(
                        avatar: Icon(
                          _onlyFavorites
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 16,
                          color: _onlyFavorites
                              ? Colors.white
                              : AppTheme.terracotta,
                        ),
                        label: const Text('Favoris'),
                        selected: _onlyFavorites,
                        onSelected: (value) {
                          setState(() => _onlyFavorites = value);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Filtres âge et sexe
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const Text(
                        'Âge : ',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.mutedText,
                        ),
                      ),
                      for (final age in ['Tous', 'Junior', 'Adulte', 'Senior'])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(
                              age,
                              style: const TextStyle(fontSize: 12),
                            ),
                            selected: _selectedAgeGroup == age,
                            onSelected: (_) {
                              setState(() => _selectedAgeGroup = age);
                            },
                          ),
                        ),
                      const SizedBox(width: 8),
                      const Text(
                        'Sexe : ',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.mutedText,
                        ),
                      ),
                      for (final gender in ['Tous', 'Mâle', 'Femelle'])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(
                              gender,
                              style: const TextStyle(fontSize: 12),
                            ),
                            selected: _selectedGender == gender,
                            onSelected: (_) {
                              setState(() => _selectedGender = gender);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Grille responsive (GridView.builder)
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 56,
                            color: AppTheme.mutedText,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Aucun animal ne correspond aux filtres sélectionnés.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                                _selectedSpecies = 'All';
                                _selectedAgeGroup = 'Tous';
                                _selectedGender = 'Tous';
                                _onlyFavorites = false;
                              });
                            },
                            child: const Text('Réinitialiser les filtres'),
                          ),
                        ],
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth >= 700
                          ? 3
                          : 2;
                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.74,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final animal = filtered[index];
                          return AnimalCard(
                            animal: animal,
                            onTap: () => _openDetails(animal),
                            onFavoriteToggle: () => _toggleFavorite(animal),
                            onLongPress: () => _showContextActions(animal),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
