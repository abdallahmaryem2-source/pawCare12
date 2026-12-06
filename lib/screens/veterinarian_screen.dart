import 'package:flutter/material.dart';

import '../models/veterinarian.dart';
import '../models/vet_appointment.dart';
import '../services/animal_service.dart';
import '../services/map_service.dart';
import '../services/veterinarian_service.dart';
import '../theme/app_theme.dart';
import '../widgets/veterinarian_avatar.dart';
import 'veterinarian_profile_screen.dart';
import 'veterinarian_editor_screen.dart';

class VeterinarianScreen extends StatefulWidget {
  const VeterinarianScreen({
    super.key,
    required this.veterinarianService,
    required this.animalService,
  });

  final VeterinarianService veterinarianService;
  final AnimalService animalService;

  @override
  State<VeterinarianScreen> createState() => _VeterinarianScreenState();
}

class _VeterinarianScreenState extends State<VeterinarianScreen> {
  final _searchController = TextEditingController();
  String _city = 'Toutes';
  String _specialty = 'Toutes';
  bool _favoritesOnly = false;
  int _section = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Veterinarian> _filtered() {
    final query = _searchController.text.trim().toLowerCase();
    return widget.veterinarianService.veterinarians.where((vet) {
      if (_city != 'Toutes' && vet.city != _city) {
        return false;
      }
      if (_specialty != 'Toutes' && vet.specialty != _specialty) {
        return false;
      }
      if (_favoritesOnly && !widget.veterinarianService.isFavorite(vet.id)) {
        return false;
      }
      return query.isEmpty ||
          [
            vet.name,
            vet.clinicName,
            vet.specialty,
            vet.city,
            vet.address,
          ].any((text) => text.toLowerCase().contains(query));
    }).toList();
  }

  Future<void> _addVeterinarian() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => VeterinarianEditorScreen(
          veterinarianService: widget.veterinarianService,
        ),
      ),
    );
  }

  void _openProfile(Veterinarian vet) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => VeterinarianProfileScreen(
          veterinarian: vet,
          veterinarianService: widget.veterinarianService,
          animalService: widget.animalService,
        ),
      ),
    );
  }

  Future<void> _cancel(VetAppointment appointment) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler cette demande ?'),
        content: Text(
          'La demande pour ${appointment.petName} sera retirée de cet appareil.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Garder'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
    if (accepted == true) {
      await widget.veterinarianService.cancelAppointment(appointment.id);
    }
  }

  void _resetFilters() => setState(() {
    _searchController.clear();
    _city = 'Toutes';
    _specialty = 'Toutes';
    _favoritesOnly = false;
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: widget.veterinarianService,
        builder: (context, _) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Santé animale',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Vétérinaires',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Recherchez un cabinet selon la ville et la spécialité.',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppTheme.mutedText),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'Ajouter un vétérinaire',
                        onPressed: _addVeterinarian,
                        icon: const Icon(Icons.person_add_alt_1_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(
                        value: 0,
                        icon: Icon(Icons.search),
                        label: Text('Annuaire'),
                      ),
                      ButtonSegment(
                        value: 1,
                        icon: Icon(Icons.calendar_month_outlined),
                        label: Text('Mes rendez-vous'),
                      ),
                    ],
                    selected: {_section},
                    onSelectionChanged: (value) =>
                        setState(() => _section = value.first),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _section == 0
                  ? _buildDirectory(context)
                  : _buildAppointments(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDirectory(BuildContext context) {
    final vets = _filtered();
    final service = widget.veterinarianService;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          sliver: SliverList.list(
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.softSage, AppTheme.beigeCard],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 26,
                      child: Icon(Icons.health_and_safety_outlined, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${service.veterinarians.length} professionnels',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Répertoire de démonstration · coordonnées à vérifier',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Nom, cabinet, adresse…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Effacer la recherche',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        ),
                ),
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cityDropdown = DropdownButtonFormField<String>(
                    initialValue: _city,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Ville',
                      prefixIcon: Icon(Icons.location_city_outlined),
                    ),
                    items: ['Toutes', ...service.cities]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _city = value ?? 'Toutes'),
                  );
                  final specialtyDropdown = DropdownButtonFormField<String>(
                    initialValue: _specialty,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Spécialité',
                      prefixIcon: Icon(Icons.medical_information_outlined),
                    ),
                    items: ['Toutes', ...service.specialties]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _specialty = value ?? 'Toutes'),
                  );
                  if (constraints.maxWidth < 430) {
                    return Column(
                      children: [
                        cityDropdown,
                        const SizedBox(height: 10),
                        specialtyDropdown,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: cityDropdown),
                      const SizedBox(width: 10),
                      Expanded(child: specialtyDropdown),
                    ],
                  );
                },
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                runSpacing: 0,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilterChip(
                    selected: _favoritesOnly,
                    avatar: Icon(
                      _favoritesOnly ? Icons.favorite : Icons.favorite_border,
                      size: 17,
                    ),
                    label: Text('Favoris (${service.favoriteIds.length})'),
                    onSelected: (value) =>
                        setState(() => _favoritesOnly = value),
                  ),
                  Text(
                    '${vets.length} résultat${vets.length > 1 ? 's' : ''}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppTheme.mutedText),
                  ),
                  if (_city != 'Toutes' ||
                      _specialty != 'Toutes' ||
                      _searchController.text.isNotEmpty ||
                      _favoritesOnly)
                    TextButton(
                      onPressed: _resetFilters,
                      child: const Text('Tout effacer'),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              if (vets.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 36,
                    horizontal: 18,
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.person_search_outlined,
                        size: 54,
                        color: AppTheme.mutedText,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Aucun vétérinaire ne correspond à ces critères.',
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: _resetFilters,
                        child: const Text('Réinitialiser les filtres'),
                      ),
                    ],
                  ),
                )
              else
                for (final vet in vets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _VeterinarianCard(
                      veterinarian: vet,
                      isFavorite: service.isFavorite(vet.id),
                      onTap: () => _openProfile(vet),
                      onFavorite: () => service.toggleFavorite(vet.id),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAppointments(BuildContext context) {
    final appointments = widget.veterinarianService.upcomingAppointments;
    if (appointments.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.event_available_outlined,
                size: 56,
                color: AppTheme.sageGreen,
              ),
              const SizedBox(height: 12),
              Text(
                'Pas encore de rendez-vous',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                'Ouvrez une fiche vétérinaire pour enregistrer une demande.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: appointments.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) => _AppointmentCard(
        appointment: appointments[index],
        onCancel: () => _cancel(appointments[index]),
      ),
    );
  }
}

class _VeterinarianCard extends StatelessWidget {
  const _VeterinarianCard({
    required this.veterinarian,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
  });
  final Veterinarian veterinarian;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            VeterinarianAvatar(imageAsset: veterinarian.imageAsset, radius: 29),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    veterinarian.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    veterinarian.clinicName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 5,
                    runSpacing: 3,
                    children: [
                      _SmallTag(
                        icon: Icons.medical_information_outlined,
                        text: veterinarian.specialty,
                      ),
                      _SmallTag(
                        icon: Icons.location_on_outlined,
                        text: veterinarian.city,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: Color(0xFFE0A23B),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        veterinarian.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.schedule_outlined,
                        size: 14,
                        color: AppTheme.mutedText,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          veterinarian.hours,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.mutedText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  tooltip: isFavorite
                      ? 'Retirer des favoris'
                      : 'Ajouter aux favoris',
                  onPressed: onFavorite,
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? AppTheme.terracotta : null,
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _SmallTag extends StatelessWidget {
  const _SmallTag({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12),
        const SizedBox(width: 3),
        Text(
          text,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.appointment, required this.onCancel});
  final VetAppointment appointment;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(
      context,
    ).formatMediumDate(appointment.startsAt);
    final time = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(appointment.startsAt));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  child: Icon(Icons.medical_services_outlined),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appointment.veterinarianName,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        appointment.clinicName,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Annuler la demande',
                  onPressed: onCancel,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(height: 22),
            _AppointmentLine(icon: Icons.event_outlined, text: '$date · $time'),
            _AppointmentLine(
              icon: Icons.pets_outlined,
              text: '${appointment.petName} · ${appointment.reason}',
            ),
            _AppointmentLine(
              icon: Icons.location_on_outlined,
              text: '${appointment.address}, ${appointment.city}',
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => MapService.openLocationInMaps(
                  '${appointment.address}, ${appointment.city}',
                ),
                icon: const Icon(Icons.directions_outlined),
                label: const Text('Itinéraire'),
              ),
            ),
            Text(
              'Demande locale · appelez le cabinet pour confirmer',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: AppTheme.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentLine extends StatelessWidget {
  const _AppointmentLine({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    ),
  );
}
