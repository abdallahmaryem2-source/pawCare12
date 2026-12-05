import 'package:url_launcher/url_launcher.dart';

/// Service chargé d'ouvrir Google Maps et les actions de contact via url_launcher.
class MapService {
  MapService._();

  /// Ouvre l'emplacement fourni dans Google Maps ou le navigateur par défaut.
  static Future<bool> openLocationInMaps(String location) async {
    final encodedQuery = Uri.encodeComponent(location);
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$encodedQuery',
    );
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// Lance l'application Téléphone pour appeler le refuge ou le contact.
  static Future<bool> callPhone(String phoneNumber) async {
    final cleaned = phoneNumber.replaceAll(RegExp(r'\s+'), '');
    final uri = Uri.parse('tel:$cleaned');
    try {
      return await launchUrl(uri);
    } catch (_) {
      return false;
    }
  }
}
