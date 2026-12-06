import 'package:flutter/material.dart';

import '../models/adoption_request.dart';
import '../models/animal.dart';
import '../services/animal_service.dart';
import '../theme/app_theme.dart';
import '../utils/form_validators.dart';
import '../widgets/custom_button.dart';

/// 04 — Adoption Form Screen : formulaire complet d'adoption avec contrôles Material.
class AdoptionFormScreen extends StatefulWidget {
  const AdoptionFormScreen({
    super.key,
    required this.animal,
    required this.animalService,
  });

  final Animal animal;
  final AnimalService animalService;

  @override
  State<AdoptionFormScreen> createState() => _AdoptionFormScreenState();
}

class _AdoptionFormScreenState extends State<AdoptionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _phoneController;

  String _housingType = 'Appartement';
  String _experience = 'Première adoption';
  bool _confirmed = false;
  bool _isSubmitting = false;

  static const List<String> _housingOptions = [
    'Appartement',
    'Maison avec jardin',
    'Ferme / Terrain',
  ];

  static const List<String> _experienceOptions = [
    'Première adoption',
    'Intermédiaire',
    'Expérimenté',
  ];

  @override
  void initState() {
    super.initState();
    final user = widget.animalService.user;
    _fullNameController = TextEditingController(text: user.name);
    _phoneController = TextEditingController(text: user.phone);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final fullName = _fullNameController.text.trim();
    final phone = _phoneController.text.trim();

    if (!_formKey.currentState!.validate()) return;

    if (!_confirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez cocher la case de confirmation d\'adoption responsable.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final request = AdoptionRequest(
      id: 'req_${DateTime.now().millisecondsSinceEpoch}',
      animalId: widget.animal.id,
      animalName: widget.animal.name,
      animalImage: widget.animal.image,
      fullName: fullName,
      phone: phone,
      housingType: _housingType,
      experience: _experience,
      status: 'En attente',
      createdAt: DateTime.now(),
    );

    await widget.animalService.addAdoptionRequest(request);
    if (!mounted) return;
    Navigator.pop(context, request);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demande d\'adoption')),
      body: Form(
        key: _formKey,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Rappel de l'animal sélectionné
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            widget.animal.image,
                            width: 68,
                            height: 68,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 68,
                              height: 68,
                              color: AppTheme.beigeCard,
                              child: const Icon(Icons.pets),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.animal.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${widget.animal.breed} • ${widget.animal.age}',
                                style: const TextStyle(
                                  color: AppTheme.mutedText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.animal.location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.sageGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Nom et prénom
                const Text(
                  'Vos coordonnées',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _fullNameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nom et prénom',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) => FormValidators.requiredText(
                    value,
                    label: 'Le nom complet',
                    minLength: 3,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Numéro de téléphone',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: FormValidators.phone,
                ),
                const SizedBox(height: 20),

                // Type de logement (RadioListTile)
                const Text(
                  'Type de logement',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                RadioGroup<String>(
                  groupValue: _housingType,
                  onChanged: (value) {
                    if (value != null) setState(() => _housingType = value);
                  },
                  child: Card(
                    child: Column(
                      children: [
                        for (final option in _housingOptions)
                          RadioListTile<String>(
                            title: Text(option),
                            value: option,
                            activeColor: AppTheme.sageGreen,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Expérience avec les animaux (RadioListTile)
                const Text(
                  'Expérience avec les animaux',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                RadioGroup<String>(
                  groupValue: _experience,
                  onChanged: (value) {
                    if (value != null) setState(() => _experience = value);
                  },
                  child: Card(
                    child: Column(
                      children: [
                        for (final exp in _experienceOptions)
                          RadioListTile<String>(
                            title: Text(exp),
                            value: exp,
                            activeColor: AppTheme.warmBrown,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Checkbox de confirmation
                Card(
                  color: AppTheme.softSage.withValues(alpha: 0.45),
                  child: CheckboxListTile(
                    value: _confirmed,
                    activeColor: AppTheme.sageGreen,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text(
                      'Je confirme disposer du temps, des ressources et d\'un environnement adapté pour accueillir cet animal durablement.',
                      style: TextStyle(fontSize: 13.5),
                    ),
                    onChanged: (value) {
                      setState(() => _confirmed = value ?? false);
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Boutons Submit & Annuler
                CustomButton(
                  label: _isSubmitting ? 'Envoi en cours...' : 'Submit',
                  icon: Icons.send_rounded,
                  onPressed: _isSubmitting ? null : _submit,
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Annuler et retourner à la fiche'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
