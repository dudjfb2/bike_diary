import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/widgets.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../providers/bikes_provider.dart';
import '../../../providers/rides_provider.dart';
import '../bikes/bike_details_screen.dart';
import '../bikes/bikes_screen.dart';
import '../rides/ride_form_screen.dart';

/// Екран 4 — Головний екран / Дашборд (FR-06, FR-11, FR-15).
/// Задовольняє вимоги ЛР №5 (п. 1.1, 3.3):
/// - Динамічне отримання даних через [RidesProvider] та [BikesProvider]
/// - Персоналізоване привітання користувача
/// - Перехід до форми створення поїздки та до сервісу
class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key, this.onNavigateToService});

  final VoidCallback? onNavigateToService;

  String _getUserGreetingName() {
    final user = AuthRepository.instance.currentUser;
    if (user != null) {
      if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
        return user.displayName!.trim();
      }
      if (user.email != null && user.email!.contains('@')) {
        final prefix = user.email!.split('@').first;
        if (prefix.isNotEmpty) {
          return prefix[0].toUpperCase() + prefix.substring(1);
        }
      }
    }
    return 'Велосипедист';
  }

  // Bar chart data (heights as fractions 0..1)
  static const List<double> _barData = [0.40, 0.70, 0.25, 1.00, 0.55, 0.80, 0.30];
  static const int _todayIndex = 3;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final ridesProvider = context.watch<RidesProvider>();
    final bikesProvider = context.watch<BikesProvider>();

    final totalKm = ridesProvider.totalDistanceKm;
    final primaryBike = bikesProvider.primaryBike;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Привітання користувача
          Text(
            'Привіт, ${_getUserGreetingName()} 👋',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 16),

          // Картка тижневої статистики
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Цього тижня',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  '${totalKm.toStringAsFixed(1).replaceAll('.', ',')} км',
                  style: textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                // Міні-гістограма активності
                SizedBox(
                  height: 64,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(_barData.length, (i) {
                      final isToday = i == _todayIndex;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: FractionallySizedBox(
                            alignment: Alignment.bottomCenter,
                            heightFactor: _barData[i],
                            child: Container(
                              decoration: BoxDecoration(
                                color: isToday
                                    ? colorScheme.primary
                                    : colorScheme.primaryContainer,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Рядок швидких дій
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Нова поїздка',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RideFormScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SecondaryButton(
                  label: 'Сервіс',
                  onPressed: () {
                    if (onNavigateToService != null) {
                      onNavigateToService!();
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Секція улюблених маршрутів
          Text(
            'Улюблені — повторити в один дотик',
            style: textTheme.labelMedium?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FavouriteChip(
                  label: 'Ранкова',
                  distance: '24,6 км',
                  selected: true,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RideFormScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                _FavouriteChip(
                  label: 'До роботи',
                  distance: '8,9 км',
                  selected: false,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RideFormScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Секція основного велосипеда
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Основний велосипед',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const BikesScreen()),
                  );
                },
                child: const Text('Всі велосипеди →'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (primaryBike != null)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BikeDetailsScreen(bikeId: primaryBike.id),
                  ),
                );
              },
              child: InfoCard(
                title: primaryBike.name,
                subtitle:
                    'Пробіг ${primaryBike.mileageKm.toStringAsFixed(0)} км · наступне ТО через ${primaryBike.kmUntilService.toStringAsFixed(0)} км',
                icon: Icons.directions_bike,
                outlined: true,
              ),
            )
          else
            OutlinedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Додати велосипед'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const BikesScreen()),
                );
              },
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _FavouriteChip extends StatelessWidget {
  const _FavouriteChip({
    required this.label,
    required this.distance,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String distance;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return FilterChip(
      avatar: Icon(
        Icons.star,
        size: 16,
        color: selected
            ? colorScheme.onPrimaryContainer
            : colorScheme.onSurfaceVariant,
      ),
      label: Text('$label · $distance'),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      backgroundColor: colorScheme.surface,
      selectedColor: colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: selected
            ? colorScheme.onPrimaryContainer
            : colorScheme.onSurfaceVariant,
        fontSize: 14,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: colorScheme.outline),
      ),
    );
  }
}
