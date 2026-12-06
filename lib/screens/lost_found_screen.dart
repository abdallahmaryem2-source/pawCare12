import 'package:flutter/material.dart';

import '../models/lost_pet.dart';
import '../services/animal_service.dart';
import '../services/map_service.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import '../widgets/page_intro.dart';
import '../utils/form_validators.dart';
import '../widgets/custom_button.dart';

/// 05 — Lost & Found Screen : signalement d'animaux perdus/trouvés et carte.
class LostFoundScreen extends StatefulWidget {
  const LostFoundScreen({super.key, required this.animalService});

  final AnimalService animalService;

  @override
  State<LostFoundScreen> createState() => _LostFoundScreenState();
}

class _LostFoundScreenState extends State<LostFoundScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String _reportType = 'Lost';
  String _selectedSpecies = 'Dogs';
  String _filterType = 'All';
  bool _showForm = false;

  @override
  void initState() {
    super.initState();
    _phoneController.text = widget.animalService.user.phone;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String _defaultImageForSpecies(String species) {
    switch (species) {
      case 'Cats':
        return 'assets/images/cat_oscar.png';
      case 'Others':
        return 'assets/images/rabbit_coco.png';
      default:
        return 'assets/images/dog_milo.png';
    }
  }

  Future<void> _submitReport() async {
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    final location = _locationController.text.trim();
    final phone = _phoneController.text.trim();

    if (!_formKey.currentState!.validate()) return;

    final report = LostPet(
      id: 'lp_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      species: _selectedSpecies,
      description: description,
      location: location,
      type: _reportType,
      image: _defaultImageForSpecies(_selectedSpecies),
      contactPhone: phone.isEmpty ? widget.animalService.user.phone : phone,
      reportedAt: DateTime.now(),
    );

    await widget.animalService.addLostPet(report);
    if (!mounted) return;

    _nameController.clear();
    _descriptionController.clear();
    _locationController.clear();
    setState(() => _showForm = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _reportType == 'Lost'
              ? 'Signalement « Animal perdu » publié.'
              : 'Signalement « Animal trouvé » publié.',
        ),
        backgroundColor: AppTheme.sageGreen,
      ),
    );
  }

  Future<void> _openMap(String location) async {
    final ok = await MapService.openLocationInMaps(location);
    if (!ok && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Localisation : $location')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final reports = widget.animalService.lostPets.where((pet) {
      if (_filterType == 'All') return true;
      return pet.type == _filterType;
    }).toList();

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
                        eyebrow: 'Communauté PawCare',
                        title: 'Perdus & Trouvés',
                        subtitle:
                            'Aidez à réunir les animaux et leurs familles.',
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => setState(() => _showForm = !_showForm),
                      icon: Icon(_showForm ? Icons.close : Icons.add_alert),
                      label: Text(_showForm ? 'Fermer' : 'Signaler'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Filtres All / Lost / Found
                Row(
                  children: [
                    for (final entry in const {
                      'All': 'Tous',
                      'Lost': 'Perdus',
                      'Found': 'Trouvés',
                    }.entries)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(entry.value),
                          selected: _filterType == entry.key,
                          onSelected: (_) {
                            setState(() => _filterType = entry.key);
                          },
                        ),
                      ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _openMap('Refuge animalier près de moi'),
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: const Text('Refuges'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                if (_showForm) ...[
                  Form(
                    key: _formKey,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Nouveau signalement',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            RadioGroup<String>(
                              groupValue: _reportType,
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _reportType = value);
                                }
                              },
                              child: const Row(
                                children: [
                                  Expanded(
                                    child: RadioListTile<String>(
                                      contentPadding: EdgeInsets.zero,
                                      title: Text('Animal perdu'),
                                      value: 'Lost',
                                      activeColor: AppTheme.terracotta,
                                    ),
                                  ),
                                  Expanded(
                                    child: RadioListTile<String>(
                                      contentPadding: EdgeInsets.zero,
                                      title: Text('Animal trouvé'),
                                      value: 'Found',
                                      activeColor: AppTheme.sageGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              children: [
                                for (final sp in ['Dogs', 'Cats', 'Others'])
                                  ChoiceChip(
                                    label: Text(sp),
                                    selected: _selectedSpecies == sp,
                                    onSelected: (_) =>
                                        setState(() => _selectedSpecies = sp),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: const InputDecoration(
                                labelText: 'Nom ou signe distinctif',
                                hintText:
                                    'Ex : Rex, chaton tigré collier rouge...',
                              ),
                              validator: (value) => FormValidators.requiredText(
                                value,
                                label: 'Le nom ou signe distinctif',
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _descriptionController,
                              maxLines: 3,
                              minLines: 2,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: const InputDecoration(
                                labelText: 'Description',
                                hintText:
                                    'Couleur, comportement, circonstances...',
                              ),
                              validator: (value) => FormValidators.requiredText(
                                value,
                                label: 'La description',
                                minLength: 10,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _locationController,
                              textCapitalization: TextCapitalization.words,
                              validator: (value) => FormValidators.requiredText(
                                value,
                                label: 'Le lieu',
                                minLength: 3,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Emplacement / Quartier',
                                hintText: 'Ex : Parc Monceau, Paris',
                                suffixIcon: IconButton(
                                  tooltip: 'Vérifier sur la carte',
                                  icon: const Icon(Icons.map_outlined),
                                  onPressed: () {
                                    final loc = _locationController.text.trim();
                                    _openMap(
                                      loc.isEmpty ? 'Refuge animalier' : loc,
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Téléphone de contact',
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                              validator: FormValidators.phone,
                            ),
                            const SizedBox(height: 14),
                            CustomButton(
                              label: 'Publier le signalement',
                              icon: Icons.check_circle_outline,
                              onPressed: _submitReport,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                for (final pet in reports)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.asset(
                                    pet.image,
                                    width: 72,
                                    height: 72,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 72,
                                      height: 72,
                                      color: AppTheme.beigeCard,
                                      child: const Icon(Icons.pets),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: pet.type == 'Lost'
                                                  ? AppTheme.terracotta
                                                        .withValues(alpha: 0.15)
                                                  : AppTheme.softSage,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              pet.type == 'Lost'
                                                  ? 'PERDU'
                                                  : 'TROUVÉ',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: pet.type == 'Lost'
                                                    ? AppTheme.terracotta
                                                    : AppTheme.deepBrown,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            pet.species,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.mutedText,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        pet.name,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on_outlined,
                                            size: 15,
                                            color: AppTheme.sageGreen,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              pet.location,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: AppTheme.sageGreen,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              pet.description,
                              style: const TextStyle(height: 1.4),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _openMap(pet.location),
                                    icon: const Icon(Icons.map_outlined),
                                    label: const Text('Ouvrir la carte'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        ShareService.shareLostPet(pet),
                                    icon: const Icon(Icons.share_outlined),
                                    label: const Text('Partager'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
