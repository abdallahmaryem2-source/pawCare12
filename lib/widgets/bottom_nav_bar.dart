import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Barre de navigation principale pour les cinq espaces PawCare.
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.favoritesCount,
    required this.lostFoundCount,
    required this.veterinarianFavoritesCount,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final int favoritesCount;
  final int lostFoundCount;
  final int veterinarianFavoritesCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.warmSurface,
      indicatorColor: AppTheme.softSage,
      elevation: 4,
      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home, color: AppTheme.deepBrown),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Badge(
            isLabelVisible: favoritesCount > 0,
            label: Text('$favoritesCount'),
            child: const Icon(Icons.pets_outlined),
          ),
          selectedIcon: const Icon(Icons.pets, color: AppTheme.deepBrown),
          label: 'Explore',
        ),
        NavigationDestination(
          icon: Badge(
            isLabelVisible: veterinarianFavoritesCount > 0,
            label: Text('$veterinarianFavoritesCount'),
            child: const Icon(Icons.medical_services_outlined),
          ),
          selectedIcon: const Icon(
            Icons.medical_services,
            color: AppTheme.deepBrown,
          ),
          label: 'Vétos',
        ),
        NavigationDestination(
          icon: Badge(
            isLabelVisible: lostFoundCount > 0,
            label: Text('$lostFoundCount'),
            backgroundColor: AppTheme.terracotta,
            child: const Icon(Icons.campaign_outlined),
          ),
          selectedIcon: const Icon(Icons.campaign, color: AppTheme.deepBrown),
          label: 'Lost & Found',
        ),
        const NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person, color: AppTheme.deepBrown),
          label: 'Profile',
        ),
      ],
    );
  }
}
