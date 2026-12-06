/// Validateurs réutilisés par les formulaires PawCare.
class FormValidators {
  FormValidators._();

  static String? requiredText(
    String? value, {
    required String label,
    int minLength = 2,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label est obligatoire.';
    if (text.length < minLength) {
      return 'Saisissez au moins $minLength caractères.';
    }
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'L’adresse e-mail est obligatoire.';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(text)) {
      return 'Entrez une adresse e-mail valide.';
    }
    return null;
  }

  static String? phone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Le téléphone est obligatoire.';
    if (text.replaceAll(RegExp(r'\D'), '').length < 8) {
      return 'Entrez un numéro valide (au moins 8 chiffres).';
    }
    return null;
  }
}
