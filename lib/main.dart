import 'package:flutter/material.dart';

import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lost_found_screen.dart';
import 'screens/profile_screen.dart';
import 'services/animal_service.dart';
import 'theme/app_theme.dart';
import 'widgets/bottom_nav_bar.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PawCareApp());
}

/// Point d'entrée principal de l'application PawCare.
class PawCareApp extends StatefulWidget {
  const PawCareApp({super.key, this.animalService});

  final AnimalService? animalService;

  @override
  State<PawCareApp> createState() => _PawCareAppState();
}

class _PawCareAppState extends State<PawCareApp> {
  late final AnimalService _animalService;

  @override
  void initState() {
    super.initState();
    _animalService = widget.animalService ?? AnimalService();
    _animalService.loadData();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _animalService,
      builder: (context, _) {
        return MaterialApp(
          title: 'PawCare',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _animalService.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          home: MainShell(animalService: _animalService),
        );
      },
    );
  }
}

/// Conteneur principal gérant la navigation inférieure entre les écrans racines.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.animalService});

  final AnimalService animalService;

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

  void _navigateToLostFound() {
    setState(() => _currentIndex = 2);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        animalService: widget.animalService,
        onNavigateToExplore: _navigateToExplore,
        onNavigateToLostFound: _navigateToLostFound,
      ),
      ExploreScreen(
        animalService: widget.animalService,
        initialCategory: _exploreCategory,
        initialQuery: _exploreQuery,
      ),
      LostFoundScreen(animalService: widget.animalService),
      ProfileScreen(animalService: widget.animalService),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        favoritesCount: widget.animalService.favoriteAnimals.length,
        lostFoundCount: widget.animalService.lostPets.length,
      ),
    );
  }
}
