import 'package:flutter/material.dart';

import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lost_found_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/veterinarian_screen.dart';
import 'services/animal_service.dart';
import 'services/veterinarian_service.dart';
import 'theme/app_theme.dart';
import 'widgets/bottom_nav_bar.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PawCareApp());
}

/// Point d'entrée principal de l'application PawCare.
class PawCareApp extends StatefulWidget {
  const PawCareApp({super.key, this.animalService, this.veterinarianService});

  final AnimalService? animalService;
  final VeterinarianService? veterinarianService;

  @override
  State<PawCareApp> createState() => _PawCareAppState();
}

class _PawCareAppState extends State<PawCareApp> {
  late final AnimalService _animalService;
  late final VeterinarianService _veterinarianService;

  @override
  void initState() {
    super.initState();
    _animalService = widget.animalService ?? AnimalService();
    _veterinarianService = widget.veterinarianService ?? VeterinarianService();
    _animalService.loadData();
    _veterinarianService.loadData();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_animalService, _veterinarianService]),
      builder: (context, _) => MaterialApp(
        title: 'PawCare',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _animalService.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: MainShell(
          animalService: _animalService,
          veterinarianService: _veterinarianService,
        ),
      ),
    );
  }
}

/// Conteneur principal gérant la navigation inférieure entre les écrans racines.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.animalService,
    required this.veterinarianService,
  });

  final AnimalService animalService;
  final VeterinarianService veterinarianService;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  String _exploreCategory = 'All';
  String _exploreQuery = '';

  void _navigateToExplore({String? category, String? query}) {
    setState(() {
      _exploreCategory = category ?? 'All';
      _exploreQuery = query ?? '';
      _currentIndex = 1;
    });
  }

  void _navigateToLostFound() => setState(() => _currentIndex = 3);
  void _navigateToVeterinarians() => setState(() => _currentIndex = 2);

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        animalService: widget.animalService,
        onNavigateToExplore: _navigateToExplore,
        onNavigateToLostFound: _navigateToLostFound,
        onNavigateToVeterinarians: _navigateToVeterinarians,
      ),
      ExploreScreen(
        animalService: widget.animalService,
        initialCategory: _exploreCategory,
        initialQuery: _exploreQuery,
      ),
      VeterinarianScreen(
        veterinarianService: widget.veterinarianService,
        animalService: widget.animalService,
      ),
      LostFoundScreen(animalService: widget.animalService),
      ProfileScreen(animalService: widget.animalService),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        favoritesCount: widget.animalService.favoriteAnimals.length,
        lostFoundCount: widget.animalService.lostPets.length,
        veterinarianFavoritesCount:
            widget.veterinarianService.favoriteIds.length,
      ),
    );
  }
}
