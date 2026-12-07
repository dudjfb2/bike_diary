import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/bike.dart';
import '../../../data/services/analytics_service.dart';
import '../../../providers/bikes_provider.dart';
import 'bike_details_screen.dart';
import 'bike_form_screen.dart';

/// Екран 8 — Мої велосипеди / Гараж (FR-08, FR-10).
/// Задовольняє вимоги ЛР №5 (п. 1.2, 2.1, 3.3):
/// - Відображення списку об'єктів у вигляді сітки [GridView.builder]
/// - Керування станом через [BikesProvider]
/// - Відображення основного велосипеда та пробігу
class BikesScreen extends StatefulWidget {
  const BikesScreen({super.key});

  @override
  State<BikesScreen> createState() => _BikesScreenState();
}

class _BikesScreenState extends State<BikesScreen> {
  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreenView('BikesScreen');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Consumer<BikesProvider>(
      builder: (context, provider, _) {
        final bikes = provider.bikes;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Мої велосипеди'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Інформаційний банер гаража
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.garage_outlined, size: 28, color: colorScheme.onSecondaryContainer),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Гараж: ${bikes.length} ${bikes.length == 1 ? "велосипед" : "велосипеди"}',
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSecondaryContainer,
                              ),
                            ),
                            Text(
                              'Основний велосипед використовується за замовчуванням для нових поїздок.',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSecondaryContainer.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Сітка велосипедів через GridView.builder
                Expanded(
                  child: bikes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.directions_bike_outlined, size: 56, color: colorScheme.outline),
                              const SizedBox(height: 12),
                              Text(
                                'У гаражі поки немає велосипедів',
                                style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
                              ),
                              const SizedBox(height: 8),
                              FilledButton.tonal(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const BikeFormScreen()),
                                  );
                                },
                                child: const Text('Додати перший велосипед'),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.72,
                          ),
                          itemCount: bikes.length,
                          itemBuilder: (context, index) {
                            final bike = bikes[index];
                            return _BikeGridCard(
                              bike: bike,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => BikeDetailsScreen(bikeId: bike.id),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            icon: const Icon(Icons.add),
            label: const Text('Новий байк'),
            tooltip: 'Додати велосипед',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BikeFormScreen()),
              );
            },
          ),
        );
      },
    );
  }
}

class _BikeGridCard extends StatelessWidget {
  const _BikeGridCard({required this.bike, required this.onTap});

  final Bike bike;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: bike.isPrimary ? colorScheme.primary : colorScheme.outlineVariant,
          width: bike.isPrimary ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Фото велосипеда
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    bike.photoUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: colorScheme.surfaceContainerHighest,
                      child: Icon(Icons.directions_bike, size: 48, color: colorScheme.outline),
                    ),
                  ),
                  if (bike.isPrimary)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Основний',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Текстова інформація
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bike.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          bike.type,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${bike.mileageKm.toStringAsFixed(0)} км',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                        Text(
                          'ТО через ${bike.kmUntilService.toStringAsFixed(0)} км',
                          style: TextStyle(
                            fontSize: 11,
                            color: bike.needsServiceSoon ? Colors.red : colorScheme.outline,
                            fontWeight: bike.needsServiceSoon ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

