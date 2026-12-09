import 'package:flutter/material.dart';

import '../models/animal.dart';
import '../services/animal_service.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import '../animal_card.dart';
import '../category_card.dart';
import '../animal_details_screen.dart';

/// 01 — Home Screen : accueil, recherche rapide, catégories et recommandations.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.animalService,
    required this.onNavigateToExplore,
    required this.onNavigateToLostFound,
    required this.onNavigateToVeterinarians,
  });

  final AnimalService animalService;
  final void Function({String? category, String? query}) onNavigateToExplore;
  final VoidCallback onNavigateToLostFound;
  final VoidCallback onNavigateToVeterinarians;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  void _showQuickPreview(Animal animal) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${animal.name} • ${animal.breed}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                animal.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        ShareService.shareAnimal(animal);
                      },
                      icon: const Icon(Icons.share_outlined),
                      label: const Text('Partager'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _openDetails(animal);
                      },
                      icon: const Icon(Icons.visibility_outlined),
                      label: const Text('Voir la fiche'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.animalService.user;
    final allAnimals = widget.animalService.animals;
    final recommended = _selectedCategory == 'All'
        ? allAnimals
        : allAnimals.where((a) => a.species == _selectedCategory).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // En-tête bienvenue + logo
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/icons/pawcarehome.png',
                  width: 46,
                  height: 46,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 46,
                    height: 46,
                    color: AppTheme.softSage,
                    child: const Icon(Icons.pets, color: AppTheme.warmBrown),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bonjour, ${user.name.split(' ').first}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.mutedText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Text(
                      'PawCare',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: widget.onNavigateToLostFound,
                icon: const Icon(Icons.notifications_active_outlined),
                tooltip: 'Signalements Perdus & Trouvés',
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Bannière éditoriale PawCare
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.beigeCard, AppTheme.softSage],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Every pet deserves a home',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.warmBrown,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Give them\na new life.',
                        style: TextStyle(
                          fontSize: 22,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.deepBrown,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Discover our lovely pets.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.mutedText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => widget.onNavigateToExplore(),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        child: const Text('Explorer'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset(
                      'assets/images/pawcare_home_hero.png',
                      height: 180,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      errorBuilder: (_, __, ___) => Container(
                        height: 180,
                        color: AppTheme.warmSurface,
                        child: const Icon(
                          Icons.pets,
                          size: 48,
                          color: AppTheme.warmBrown,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Barre de recherche
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (value) {
              widget.onNavigateToExplore(query: value.trim());
            },
            decoration: InputDecoration(
              hintText: 'Rechercher un compagnon (nom, race...)',
              prefixIcon: const Icon(Icons.search, color: AppTheme.warmBrown),
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward_rounded),
                onPressed: () => widget.onNavigateToExplore(
                  query: _searchController.text.trim(),
                ),
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              onTap: widget.onNavigateToVeterinarians,
              leading: CircleAvatar(
                backgroundColor: AppTheme.softSage,
                child: Icon(
                  Icons.medical_services_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              title: const Text(
                'Un vétérinaire près de vous',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Rechercher par ville et spécialité'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            ),
          ),
          const SizedBox(height: 20),

          // Catégories : Dogs, Cats, Others
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Catégories',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () => widget.onNavigateToExplore(),
                child: const Text('Tout voir'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 112,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                CategoryCard(
                  label: 'All',
                  icon: Icons.pets,
                  count: widget.animalService.countBySpecies('All'),
                  isSelected: _selectedCategory == 'All',
                  onTap: () => setState(() => _selectedCategory = 'All'),
                ),
                const SizedBox(width: 10),
                CategoryCard(
                  label: 'Dogs',
                  icon: Icons.cruelty_free_outlined,
                  count: widget.animalService.countBySpecies('Dogs'),
                  isSelected: _selectedCategory == 'Dogs',
                  onTap: () => setState(() => _selectedCategory = 'Dogs'),
                ),
                const SizedBox(width: 10),
                CategoryCard(
                  label: 'Cats',
                  icon: Icons.emoji_nature_outlined,
                  count: widget.animalService.countBySpecies('Cats'),
                  isSelected: _selectedCategory == 'Cats',
                  onTap: () => setState(() => _selectedCategory = 'Cats'),
                ),
                const SizedBox(width: 10),
                CategoryCard(
                  label: 'Others',
                  icon: Icons.flutter_dash,
                  count: widget.animalService.countBySpecies('Others'),
                  isSelected: _selectedCategory == 'Others',
                  onTap: () => setState(() => _selectedCategory = 'Others'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Animaux recommandés
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Animaux recommandés',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () =>
                    widget.onNavigateToExplore(category: _selectedCategory),
                child: const Text('Filtrer'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 245,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recommended.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final animal = recommended[index];
                return SizedBox(
                  width: 180,
                  child: AnimalCard(
                    animal: animal,
                    compact: true,
                    onTap: () => _openDetails(animal),
                    onFavoriteToggle: () => _toggleFavorite(animal),
                    onLongPress: () => _showQuickPreview(animal),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // Carte d'accès rapide Lost & Found (valeur ajoutée PawCare)
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: widget.onNavigateToLostFound,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.softSage.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.sageGreen.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.terracotta.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.campaign_rounded,
                      color: AppTheme.terracotta,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Animal perdu ou trouvé ?',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Publiez un signalement géolocalisé ou aidez un foyer près de chez vous.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
