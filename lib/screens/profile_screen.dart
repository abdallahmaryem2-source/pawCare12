import 'package:flutter/material.dart';

import '../models/animal.dart';
import '../services/animal_service.dart';
import '../services/map_service.dart';
import '../theme/app_theme.dart';
import '../widgets/page_intro.dart';
import '../utils/form_validators.dart';
import '../animal_details_screen.dart';

/// 06 — Profile Screen : profil, demandes d'adoption, favoris, signalements et thème.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.animalService});

  final AnimalService animalService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedSection = 0;

  void _openEditProfileDialog() {
    final user = widget.animalService.user;
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: user.name);
    final emailController = TextEditingController(text: user.email);
    final phoneController = TextEditingController(text: user.phone);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Modifier mes informations'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nom complet'),
                  validator: (value) => FormValidators.requiredText(
                    value,
                    label: 'Le nom complet',
                    minLength: 3,
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: FormValidators.email,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Téléphone'),
                  validator: FormValidators.phone,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              await widget.animalService.updateUser(
                user.copyWith(
                  name: nameController.text.trim(),
                  email: emailController.text.trim(),
                  phone: phoneController.text.trim(),
                ),
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    ).whenComplete(() {
      nameController.dispose();
      emailController.dispose();
      phoneController.dispose();
    });
  }

  void _openAnimal(Animal animal) {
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

  @override
  Widget build(BuildContext context) {
    final user = widget.animalService.user;
    final requests = widget.animalService.adoptionRequests;
    final favorites = widget.animalService.favoriteAnimals;
    final reports = widget.animalService.lostPets;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const PageIntro(
            eyebrow: 'Votre espace',
            title: 'Mon Profil',
            subtitle: 'Vos demandes, favoris et préférences.',
          ),
          const SizedBox(height: 12),

          // Informations personnelles
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: AppTheme.beigeCard,
                    backgroundImage: AssetImage(user.profileImage),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.email,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.mutedText,
                          ),
                        ),
                        Text(
                          user.phone,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _openEditProfileDialog,
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Modifier le profil',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Paramètres et thème
          Card(
            child: SwitchListTile(
              secondary: const Icon(
                Icons.dark_mode_outlined,
                color: AppTheme.warmBrown,
              ),
              title: const Text(
                'Thème sombre',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Sauvegardé localement dans vos préférences',
              ),
              value: widget.animalService.isDarkMode,
              activeTrackColor: AppTheme.sageGreen,
              onChanged: widget.animalService.toggleDarkMode,
            ),
          ),
          const SizedBox(height: 16),

          // Sélecteur Demandes / Favoris / Signalements
          SegmentedButton<int>(
            segments: [
              ButtonSegment(
                value: 0,
                label: Text('Demandes (${requests.length})'),
                icon: const Icon(Icons.assignment_outlined, size: 17),
              ),
              ButtonSegment(
                value: 1,
                label: Text('Favoris (${favorites.length})'),
                icon: const Icon(Icons.favorite_outline, size: 17),
              ),
              ButtonSegment(
                value: 2,
                label: Text('Alertes (${reports.length})'),
                icon: const Icon(Icons.campaign_outlined, size: 17),
              ),
            ],
            selected: {_selectedSection},
            onSelectionChanged: (selection) {
              setState(() => _selectedSection = selection.first);
            },
          ),
          const SizedBox(height: 14),

          if (_selectedSection == 0) ...[
            if (requests.isEmpty)
              const _EmptySection(
                icon: Icons.assignment_outlined,
                message:
                    'Aucune demande d\'adoption envoyée pour le moment. Ouvrez une fiche animal et appuyez sur « Adopt Now ».',
              )
            else
              for (final req in requests)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          req.animalImage,
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.pets),
                        ),
                      ),
                      title: Text(
                        'Demande pour ${req.animalName}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text('${req.housingType} • ${req.experience}'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.softSage,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          req.status,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.deepBrown,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
          ] else if (_selectedSection == 1) ...[
            if (favorites.isEmpty)
              const _EmptySection(
                icon: Icons.favorite_border,
                message:
                    'Aucun animal en favori. Touchez le cœur ou faites un double-appui sur la photo d\'un animal.',
              )
            else
              for (final animal in favorites)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Dismissible(
                    key: ValueKey('fav_${animal.id}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: AppTheme.terracotta,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                      ),
                    ),
                    onDismissed: (_) {
                      widget.animalService.toggleFavorite(animal.id);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text('${animal.name} retiré des favoris'),
                            action: SnackBarAction(
                              label: 'Annuler',
                              onPressed: () => widget.animalService
                                  .toggleFavorite(animal.id),
                            ),
                          ),
                        );
                    },
                    child: Card(
                      child: ListTile(
                        onTap: () => _openAnimal(animal),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            animal.image,
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.pets),
                          ),
                        ),
                        title: Text(
                          animal.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text('${animal.breed} • ${animal.age}'),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    ),
                  ),
                ),
          ] else ...[
            if (reports.isEmpty)
              const _EmptySection(
                icon: Icons.campaign_outlined,
                message: 'Aucun signalement actif.',
              )
            else
              for (final pet in reports)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Dismissible(
                    key: ValueKey('rep_${pet.id}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: AppTheme.terracotta,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                      ),
                    ),
                    onDismissed: (_) async {
                      final removed = await widget.animalService.removeLostPet(
                        pet.id,
                      );
                      if (removed != null && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                'Signalement "${pet.name}" supprimé',
                              ),
                              action: SnackBarAction(
                                label: 'Annuler',
                                onPressed: () =>
                                    widget.animalService.addLostPet(removed),
                              ),
                            ),
                          );
                      }
                    },
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: pet.type == 'Lost'
                              ? AppTheme.terracotta.withValues(alpha: 0.15)
                              : AppTheme.softSage,
                          child: Icon(
                            pet.type == 'Lost'
                                ? Icons.warning_amber_rounded
                                : Icons.pets,
                            color: pet.type == 'Lost'
                                ? AppTheme.terracotta
                                : AppTheme.sageGreen,
                          ),
                        ),
                        title: Text(
                          '${pet.type == 'Lost' ? 'Perdu' : 'Trouvé'} : ${pet.name}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(pet.location),
                        trailing: IconButton(
                          tooltip: 'Ouvrir sur la carte',
                          icon: const Icon(Icons.map_outlined),
                          onPressed: () =>
                              MapService.openLocationInMaps(pet.location),
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        children: [
          Icon(icon, size: 46, color: AppTheme.mutedText),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.mutedText, height: 1.4),
          ),
        ],
      ),
    );
  }
}
