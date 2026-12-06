import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Avatar réseau/asset tolérant aux assets absents, réutilisé dans l'annuaire.
class VeterinarianAvatar extends StatelessWidget {
  const VeterinarianAvatar({
    super.key,
    required this.imageAsset,
    this.radius = 28,
  });

  final String imageAsset;
  final double radius;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: AppTheme.softSage,
    child: ClipOval(
      child: Image.asset(
        imageAsset,
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Icon(
          Icons.medical_services_outlined,
          size: radius,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    ),
  );
}
