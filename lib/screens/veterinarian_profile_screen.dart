import 'package:flutter/material.dart';

import '../models/veterinarian.dart';
import '../services/animal_service.dart';
import '../services/map_service.dart';
import '../services/veterinarian_service.dart';
import '../theme/app_theme.dart';
import 'vet_appointment_form_screen.dart';
import 'veterinarian_editor_screen.dart';

class VeterinarianProfileScreen extends StatelessWidget {
  const VeterinarianProfileScreen({
    super.key,
    required this.veterinarian,
    required this.veterinarianService,
    required this.animalService,
  });

  final Veterinarian veterinarian;
  final VeterinarianService veterinarianService;
  final AnimalService animalService;

  Future<void> _edit(BuildContext context) async {
    final updated = await Navigator.push<Veterinarian>(
      context,
      MaterialPageRoute(
        builder: (_) => VeterinarianEditorScreen(
          veterinarianService: veterinarianService,
          veterinarian: veterinarian,
        ),
      ),
    );
    if (updated != null && context.mounted) {
      Navigator.pushReplacement<void, void>(
        context,
        MaterialPageRoute(
          builder: (_) => VeterinarianProfileScreen(
            veterinarian: updated,
            veterinarianService: veterinarianService,
            animalService: animalService,
          ),
        ),
      );
    }
  }

  Future<void> _delete(BuildContext context) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cette fiche ?'),
        content: Text(
          '${veterinarian.clinicName} sera retiré de votre annuaire local.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Garder'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (accepted == true && context.mounted) {
      await veterinarianService.removeVeterinarian(veterinarian.id);
      if (context.mounted) Navigator.pop(context);
    }
  }

  Future<void> _book(BuildContext context) async {
    final booked = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => VetAppointmentFormScreen(
          veterinarian: veterinarian,
          veterinarianService: veterinarianService,
          userName: animalService.user.name,
          userPhone: animalService.user.phone,
        ),
      ),
    );
    if (booked == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rendez-vous enregistré sur cet appareil.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            actions: [
              if (veterinarian.id.startsWith('custom_')) ...[
                IconButton.filledTonal(
                  tooltip: 'Modifier la fiche',
                  onPressed: () => _edit(context),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton.filledTonal(
                  tooltip: 'Supprimer la fiche',
                  onPressed: () => _delete(context),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
              ListenableBuilder(
                listenable: veterinarianService,
                builder: (context, _) => IconButton.filledTonal(
                  tooltip: veterinarianService.isFavorite(veterinarian.id)
                      ? 'Retirer des favoris'
                      : 'Ajouter aux favoris',
                  onPressed: () =>
                      veterinarianService.toggleFavorite(veterinarian.id),
                  icon: Icon(
                    veterinarianService.isFavorite(veterinarian.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppTheme.softSage,
                child: Center(
                  child: CircleAvatar(
                    radius: 58,
                    backgroundColor: colors.surface,
                    child: ClipOval(
                      child: Image.asset(
                        veterinarian.imageAsset,
                        width: 112,
                        height: 112,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.medical_services_outlined,
                          size: 48,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            sliver: SliverList.list(
              children: [
                Text(
                  veterinarian.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  veterinarian.clinicName,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: colors.primary),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      avatar: const Icon(
                        Icons.medical_information_outlined,
                        size: 18,
                      ),
                      label: Text(veterinarian.specialty),
                    ),
                    Chip(
                      avatar: const Icon(Icons.star_rounded, size: 18),
                      label: Text(
                        veterinarian.rating > 0
                            ? '${veterinarian.rating.toStringAsFixed(1)} · Démonstration'
                            : 'Fiche ajoutée par vous',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'À propos',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  veterinarian.description,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 20),
                _InfoCard(
                  title: 'Coordonnées',
                  children: [
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      title: 'Adresse',
                      detail: '${veterinarian.address}\n${veterinarian.city}',
                    ),
                    _InfoRow(
                      icon: Icons.phone_outlined,
                      title: 'Téléphone',
                      detail: veterinarian.phone,
                    ),
                    _InfoRow(
                      icon: Icons.schedule_outlined,
                      title: 'Horaires indicatifs',
                      detail: veterinarian.hours,
                    ),
                    _InfoRow(
                      icon: Icons.email_outlined,
                      title: 'Email de démonstration',
                      detail: veterinarian.email.isEmpty
                          ? 'Non renseigné'
                          : veterinarian.email,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text(
                    'Annuaire de démonstration : vérifiez les coordonnées et disponibilités auprès du cabinet avant de vous déplacer. Les demandes de rendez-vous sont enregistrées localement et ne sont pas envoyées au cabinet.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomSheet: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => MapService.openLocationInMaps(
                    '${veterinarian.address}, ${veterinarian.city}',
                  ),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Itinéraire'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => MapService.callPhone(veterinarian.phone),
                  icon: const Icon(Icons.call_outlined),
                  label: const Text('Appeler'),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filled(
                tooltip: 'Choisir un rendez-vous',
                onPressed: () => _book(context),
                icon: const Icon(Icons.calendar_month_outlined),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.detail,
  });
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 3),
              SelectableText(detail),
            ],
          ),
        ),
      ],
    ),
  );
}
