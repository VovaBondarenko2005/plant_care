import 'package:flutter/material.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../core/repositories/auth_repository.dart';
import '../core/state/plant_data_model.dart';
import '../core/state/settings_model.dart';
import '../core/widgets/plant_image.dart';
import 'plants_screen.dart';
import 'journal_screen.dart';
import 'profile_screen.dart';
import 'plant_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _changeTab(int index) {
    setState(() => _selectedIndex = index);
    const tabs = ['home', 'plants', 'journal', 'profile'];
    FirebaseAnalytics.instance.logEvent(
      name: 'plantcare_tab_view',
      parameters: {'tab': tabs[index]},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.eco, color: AppTheme.primary),
            SizedBox(width: 8),
            Text('PlantCare', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _dashboard(),
          const PlantsScreen(),
          const JournalScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _changeTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Головна',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_florist_outlined),
            selectedIcon: Icon(Icons.local_florist),
            label: 'Рослини',
          ),
          NavigationDestination(icon: Icon(Icons.history), label: 'Журнал'),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Профіль',
          ),
        ],
      ),
    );
  }

  Widget _dashboard() {
    return Consumer<PlantDataModel>(
      builder: (context, model, child) {
        final name = (AuthRepository.instance.currentUser?.displayName ?? '')
            .trim();
        final showReminder = context.watch<SettingsModel>().showReminders;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Привіт, ${name.isEmpty ? "користувачу" : name}!',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 26),
            ),
            const SizedBox(height: 8),
            const Text('Сьогодні чудовий день, щоб подбати про рослини.'),
            const SizedBox(height: 24),
            if (showReminder) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.water_drop_outlined,
                      color: Colors.white,
                      size: 36,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Час подбати про рослини!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    Text(
                      'Перевірте свій каталог і журнал процедур.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
            ],
            Text(
              'Мої рослини (${model.plants.length})',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 21),
            ),
            const SizedBox(height: 12),
            if (model.isLoading)
              const Center(child: CircularProgressIndicator()),
            ...model.plants
                .take(3)
                .map(
                  (plant) => Card(
                    child: ListTile(
                      leading: PlantImage(url: plant.photoUrl),
                      title: Text(plant.name),
                      subtitle: Text(plant.species),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PlantDetailScreen(plantId: plant.id),
                        ),
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => _changeTab(1),
              icon: const Icon(Icons.local_florist_outlined),
              label: const Text('Усі рослини'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _changeTab(2),
              icon: const Icon(Icons.history),
              label: Text('Журнал (${model.entries.length})'),
            ),
          ],
        );
      },
    );
  }
}
