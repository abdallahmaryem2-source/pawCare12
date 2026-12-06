import 'package:flutter/material.dart';

import '../models/veterinarian.dart';
import '../models/vet_appointment.dart';
import '../services/veterinarian_service.dart';

class VetAppointmentFormScreen extends StatefulWidget {
  const VetAppointmentFormScreen({
    super.key,
    required this.veterinarian,
    required this.veterinarianService,
    required this.userName,
    required this.userPhone,
  });

  final Veterinarian veterinarian;
  final VeterinarianService veterinarianService;
  final String userName;
  final String userPhone;

  @override
  State<VetAppointmentFormScreen> createState() =>
      _VetAppointmentFormScreenState();
}

class _VetAppointmentFormScreenState extends State<VetAppointmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _petController = TextEditingController();
  late final _ownerController = TextEditingController(text: widget.userName);
  late final _phoneController = TextEditingController(text: widget.userPhone);
  DateTime _date = DateUtils.dateOnly(
    DateTime.now().add(const Duration(days: 1)),
  );
  String? _time;
  String _reason = 'Consultation générale';
  bool _saving = false;

  static const _times = [
    '09:00',
    '10:00',
    '11:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
  ];
  static const _reasons = [
    'Consultation générale',
    'Vaccination',
    'Suivi / contrôle',
    'Urgence non vitale',
    'Autre',
  ];

  @override
  void dispose() {
    _petController.dispose();
    _ownerController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final now = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(now)
          ? _date
          : now.add(const Duration(days: 1)),
      firstDate: now.add(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 90)),
      helpText: 'Choisissez une date (demande locale)',
    );
    if (selected != null) setState(() => _date = selected);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_time == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choisissez un créneau horaire.')),
      );
      return;
    }
    setState(() => _saving = true);
    final parts = _time!.split(':').map(int.parse).toList();
    final start = DateTime(
      _date.year,
      _date.month,
      _date.day,
      parts[0],
      parts[1],
    );
    final appointment = VetAppointment(
      id: 'vet_req_${DateTime.now().microsecondsSinceEpoch}',
      veterinarianId: widget.veterinarian.id,
      veterinarianName: widget.veterinarian.name,
      clinicName: widget.veterinarian.clinicName,
      city: widget.veterinarian.city,
      address: widget.veterinarian.address,
      startsAt: start,
      petName: _petController.text.trim(),
      ownerName: _ownerController.text.trim(),
      phone: _phoneController.text.trim(),
      reason: _reason,
    );
    final saved = await widget.veterinarianService.bookAppointment(appointment);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ce créneau est déjà réservé dans cette application. Choisissez-en un autre.',
          ),
        ),
      );
      return;
    }
    Navigator.pop(context, true);
  }

  String? _required(String? value, String label) =>
      value == null || value.trim().isEmpty ? '$label est obligatoire.' : null;

  @override
  Widget build(BuildContext context) {
    final vet = widget.veterinarian;
    return Scaffold(
      appBar: AppBar(title: const Text('Demander un rendez-vous')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.medical_services_outlined),
                ),
                title: Text(
                  vet.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text('${vet.clinicName} · ${vet.city}'),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _petController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nom de l’animal',
                prefixIcon: Icon(Icons.pets_outlined),
              ),
              validator: (value) => _required(value, 'Le nom de l’animal'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ownerController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Votre nom',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) => _required(value, 'Votre nom'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Téléphone de contact',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (value) {
                final phone = value?.trim() ?? '';
                if (phone.isEmpty) return 'Le téléphone est obligatoire.';
                if (phone.replaceAll(RegExp(r'\D'), '').length < 8) {
                  return 'Entrez un numéro valide (au moins 8 chiffres).';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _reason,
              decoration: const InputDecoration(
                labelText: 'Motif de la visite',
                prefixIcon: Icon(Icons.healing_outlined),
              ),
              items: _reasons
                  .map(
                    (reason) =>
                        DropdownMenuItem(value: reason, child: Text(reason)),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => _reason = value ?? _reasons.first),
            ),
            const SizedBox(height: 18),
            Text(
              'Date et heure',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _chooseDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(
                      '${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _time,
                    decoration: const InputDecoration(labelText: 'Heure'),
                    hint: const Text('Choisir'),
                    items: _times
                        .map(
                          (time) =>
                              DropdownMenuItem(value: time, child: Text(time)),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _time = value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'La demande reste enregistrée sur votre appareil. Appelez le cabinet pour confirmer le créneau; PawCare ne transmet pas encore les demandes en ligne.',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _submit,
              icon: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(
                _saving ? 'Enregistrement…' : 'Enregistrer la demande',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
