import 'package:flutter/material.dart';

import '../data/favorites_repository.dart';
import '../data/plant_repository.dart';
import '../data/progress_repository.dart';
import '../widgets/growing_plant_icon.dart';
import 'home_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.repository,
    required this.favoritesRepository,
    required this.progressRepository,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  });

  final PlantRepository repository;
  final FavoritesRepository favoritesRepository;
  final ProgressRepository progressRepository;
  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/welcome_background.jpg', fit: BoxFit.cover),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: IconButton(
                      icon: const Icon(Icons.login, color: Colors.white),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Login coming soon!')),
                        );
                      },
                    ),
                  ),
                ),
                const Spacer(),
                const GrowingPlantIcon(size: 72),
                const SizedBox(height: 12),
                Text(
                  'First Seed',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                      ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1B5E20),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          maintainState: false,
                          builder: (_) => HomeScreen(
                            repository: repository,
                            favoritesRepository: favoritesRepository,
                            progressRepository: progressRepository,
                            isDarkMode: isDarkMode,
                            onDarkModeChanged: onDarkModeChanged,
                          ),
                        ),
                      ),
                      child: const Text('Start planting', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
