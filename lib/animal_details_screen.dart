import 'package:flutter/material.dart';

import '../models/adoption_request.dart';
import '../models/animal.dart';
import '../services/animal_service.dart';
import '../services/map_service.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import '../widgets/favorite_button.dart';
import 'adoption_form_screen.dart';

/// 03 — Animal Details Screen : fiche complète, santé, refuge, favori et adoption.
class AnimalDetailsScreen extends StatefulWidget {
  const AnimalDetailsScreen({
    super.key,
    required this.animal,
    required this.animalService,
  });

  final Animal animal;
  final AnimalService animalService;

  @override
  State<AnimalDetailsScreen> createState() => _AnimalDetailsScreenState();
}

class _AnimalDetailsScreenState extends State<AnimalDetailsScreen> {
  bool _showHeartOverlay = false;

  Animal get _currentAnimal {
    return widget.animalService.animals.firstWhere(
      (a) => a.id == widget.animal.id,
      orElse: () => widget.animal,
    );
  }

  Future<void> _handleToggleFavorite({bool fromDoubleTap = false}) async {
    final added = await widget.animalService.toggleFavorite(_currentAnimal.id);
    if (!mounted) return;
    if (fromDoubleTap) {
      setState(() => _showHeartOverlay = true);
      Future.delayed(const Duration(milliseconds: 650), () {
        if (mounted) setState(() => _showHeartOverlay = false);
      });
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? '${_currentAnimal.name} enregistré dans vos favoris'
                : '${_currentAnimal.name} retiré de vos favoris',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _openMap() async {
    final launched = await MapService.openLocationInMaps(
      _currentAnimal.location,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d\'ouvrir l\'application de cartes.'),
        ),
      );
    }
  }

  Future<void> _callShelter() async {
    final launched = await MapService.callPhone(_currentAnimal.shelterPhone);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Numéro du refuge : ${_currentAnimal.shelterPhone}'),
        ),
      );
    }
  }

  Future<void> _openAdoptionForm() async {
    final result = await Navigator.push<AdoptionRequest>(
      context,
      MaterialPageRoute(
        builder: (_) => AdoptionFormScreen(
          animal: _currentAnimal,
          animalService: widget.animalService,
        ),
      ),
    );

    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Demande d\'adoption envoyée pour ${result.animalName} !',
          ),
          backgroundColor: AppTheme.sageGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final animal = _currentAnimal;

    return ListenableBuilder(
      listenable: widget.animalService,
      builder: (context, _) {
        final liveAnimal = _currentAnimal;
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 330,
                pinned: true,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .surface
                        .withValues(alpha: 0.9),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: CircleAvatar(
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .surface
                          .withValues(alpha: 0.9),
                      child: IconButton(
                        icon: const Icon(Icons.share_outlined),
                        onPressed: () => ShareService.shareAnimal(liveAnimal),
                        tooltip: 'Partager',
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 8, 12, 8),
                    child: FavoriteButton(
                      isFavorite: liveAnimal.isFavorite,
                      onToggle: () => _handleToggleFavorite(),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: GestureDetector(
                    onDoubleTap: () =>
                        _handleToggleFavorite(fromDoubleTap: true),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          liveAnimal.image,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppTheme.beigeCard,
                            child: const Icon(
                              Icons.pets,
                              size: 72,
                              color: AppTheme.warmBrown,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Text(
                              'Double-appui pour aimer',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                        if (_showHeartOverlay)
                          const Center(
                            child: Icon(
                              Icons.favorite,
                              size: 92,
                              color: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nom & disponibilité
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              liveAnimal.name,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.softSage,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              liveAnimal.isAvailable
                                  ? 'Disponible'
                                  : 'Adopté',
                              style: const TextStyle(
                                color: AppTheme.deepBrown,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${liveAnimal.breed} • ${liveAnimal.species}',
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppTheme.mutedText,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Cartes attributs : Âge, Sexe, Catégorie
                      Row(
                        children: [
                          _InfoPill(
                            icon: Icons.cake_outlined,
                            label: 'Âge',
                            value: liveAnimal.age,
                          ),
                          const SizedBox(width: 10),
                          _InfoPill(
                            icon: liveAnimal.gender == 'Mâle'
                                ? Icons.male
                                : Icons.female,
                            label: 'Sexe',
                            value: liveAnimal.gender,
                          ),
                          const SizedBox(width: 10),
                          _InfoPill(
                            icon: Icons.verified_outlined,
                            label: 'Profil',
                            value: liveAnimal.ageGroup,
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // Description
                      const Text(
                        'À propos',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        liveAnimal.description,
                        style: const TextStyle(fontSize: 15, height: 1.5),
                      ),
                      const SizedBox(height: 20),

                      // État de santé
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.softSage.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.health_and_safety_outlined,
                              color: AppTheme.sageGreen,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'État de santé',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    liveAnimal.healthStatus,
                                    style: const TextStyle(height: 1.4),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Informations du refuge
                      const Text(
                        'Informations du refuge',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.home_work_outlined,
                                    color: AppTheme.warmBrown,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      liveAnimal.location,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.phone_outlined,
                                    color: AppTheme.warmBrown,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(liveAnimal.shelterPhone),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _openMap,
                                      icon: const Icon(Icons.map_outlined),
                                      label: const Text('Localiser'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _callShelter,
                                      icon: const Icon(Icons.call_outlined),
                                      label: const Text('Appeler'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomSheet: SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color:
                        Theme.of(context).dividerColor.withValues(alpha: 0.25),
                  ),
                ),
              ),
              child: Row(
                children: [
                  FavoriteButton(
                    isFavorite: animal.isFavorite,
                    onToggle: () => _handleToggleFavorite(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      label: 'Adopt Now',
                      icon: Icons.favorite_outline,
                      onPressed: _openAdoptionForm,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: AppTheme.beigeCard.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: AppTheme.warmBrown),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppTheme.mutedText),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
