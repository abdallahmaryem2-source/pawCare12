import 'package:flutter/material.dart';

import '../models/veterinarian.dart';
import '../services/veterinarian_service.dart';
import '../utils/form_validators.dart';

class VeterinarianEditorScreen extends StatefulWidget {
  const VeterinarianEditorScreen({
    super.key,
    required this.veterinarianService,
    this.veterinarian,
  });
  final VeterinarianService veterinarianService;
  final Veterinarian? veterinarian;

  @override
  State<VeterinarianEditorScreen> createState() =>
      _VeterinarianEditorScreenState();
}

class _VeterinarianEditorScreenState extends State<VeterinarianEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.veterinarian?.name);
  late final _clinic = TextEditingController(
    text: widget.veterinarian?.clinicName,
  );
  late final _specialty = TextEditingController(
    text: widget.veterinarian?.specialty,
  );
  late final _city = TextEditingController(text: widget.veterinarian?.city);
  late final _address = TextEditingController(
    text: widget.veterinarian?.address,
  );
  late final _phone = TextEditingController(text: widget.veterinarian?.phone);
  late final _email = TextEditingController(text: widget.veterinarian?.email);
  late final _hours = TextEditingController(text: widget.veterinarian?.hours);
  late final _description = TextEditingController(
    text: widget.veterinarian?.description,
  );
  bool _saving = false;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _clinic,
      _specialty,
      _city,
      _address,
      _phone,
      _email,
      _hours,
      _description,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final existing = widget.veterinarian;
    final veterinarian = Veterinarian(
      id: existing?.id ?? 'custom_${DateTime.now().microsecondsSinceEpoch}',
      name: _name.text.trim(),
      clinicName: _clinic.text.trim(),
      specialty: _specialty.text.trim(),
      city: _city.text.trim(),
      address: _address.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      description: _description.text.trim(),
      hours: _hours.text.trim(),
      rating: existing?.rating ?? 0,
      imageAsset: existing?.imageAsset ?? 'assets/images/pawcarehome.png',
    );
    await widget.veterinarianService.saveVeterinarian(veterinarian);
    if (!mounted) return;
    Navigator.pop(context, veterinarian);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.veterinarian == null
              ? 'Ajouter un cabinet'
              : 'Modifier la fiche',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Les fiches ajoutées ici sont privées à cette installation PawCare. Aucune donnée n’est envoyée à un serveur.',
              ),
            ),
            const SizedBox(height: 18),
            _field(
              _name,
              'Nom du vétérinaire',
              Icons.person_outline,
              validator: (value) => FormValidators.requiredText(
                value,
                label: 'Le nom',
                minLength: 3,
              ),
            ),
            _field(
              _clinic,
              'Nom du cabinet',
              Icons.local_hospital_outlined,
              validator: (value) =>
                  FormValidators.requiredText(value, label: 'Le cabinet'),
            ),
            _field(
              _specialty,
              'Spécialité',
              Icons.medical_information_outlined,
              validator: (value) =>
                  FormValidators.requiredText(value, label: 'La spécialité'),
            ),
            _field(
              _city,
              'Ville',
              Icons.location_city_outlined,
              validator: (value) =>
                  FormValidators.requiredText(value, label: 'La ville'),
            ),
            _field(
              _address,
              'Adresse complète',
              Icons.location_on_outlined,
              validator: (value) => FormValidators.requiredText(
                value,
                label: 'L’adresse',
                minLength: 5,
              ),
            ),
            _field(
              _phone,
              'Téléphone',
              Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: FormValidators.phone,
            ),
            _field(
              _email,
              'E-mail (facultatif)',
              Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) return null;
                if (!RegExp(
                  r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$',
                ).hasMatch(value.trim())) {
                  return 'Entrez une adresse e-mail valide.';
                }
                return null;
              },
            ),
            _field(
              _hours,
              'Horaires',
              Icons.schedule_outlined,
              validator: (value) =>
                  FormValidators.requiredText(value, label: 'Les horaires'),
            ),
            _field(
              _description,
              'Services et présentation',
              Icons.description_outlined,
              maxLines: 4,
              validator: (value) => FormValidators.requiredText(
                value,
                label: 'La présentation',
                minLength: 10,
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Enregistrement…' : 'Enregistrer la fiche'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      textCapitalization: keyboardType == TextInputType.text
          ? TextCapitalization.sentences
          : TextCapitalization.none,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      validator: validator,
    ),
  );
}
