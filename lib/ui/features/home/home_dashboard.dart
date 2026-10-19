import 'package:flutter/material.dart';
import '../../core/widgets/widgets.dart';

import '../../../data/repositories/rides_repository.dart';
import '../rides/add_ride_screen.dart';

/// Screen 4 — Home / Dashboard (FR-06, FR-11, FR-15).
///
/// Uses data from [RidesRepository] collection.
class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key});

  // Hardcoded user name (§4.2)
  static const String _userName = 'Дмитро';
  static const String _bikeName = 'Trek Marlin 7';
  static const String _bikeSubtitle = 'Пробіг 1 240 км · наступне ТО через 260 км';

  // Bar chart data (heights as fractions 0..1)
  static const List<double> _barData = [0.40, 0.70, 0.25, 1.00, 0.55, 0.80, 0.30];
  static const int _todayIndex = 3;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: RidesRepository.instance,
      builder: (context, _) {
        final totalKm = RidesRepository.instance.totalDistanceKm;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Greeting
              Text(
                'Привіт, $_userName 👋',
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 16),

              // Weekly stats card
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
                    // Mini bar chart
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

              // Quick actions row
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Нова поїздка',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AddRideScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SecondaryButton(
                      label: 'Сервіс',
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Favourite routes section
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
                  children: const [
                    _FavouriteChip(
                      label: 'Ранкова',
                      distance: '24,6 км',
                      selected: true,
                    ),
                    SizedBox(width: 8),
                    _FavouriteChip(
                      label: 'До роботи',
                      distance: '8,9 км',
                      selected: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Primary bike section
              Text(
                'Основний велосипед',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              InfoCard(
                title: _bikeName,
                subtitle: _bikeSubtitle,
                icon: Icons.directions_bike,
                outlined: true,
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

/// Favourite-route chip widget (mirrors `.chip` / `.chip.on` from mockup).
class _FavouriteChip extends StatelessWidget {
  const _FavouriteChip({
    required this.label,
    required this.distance,
    required this.selected,
  });

  final String label;
  final String distance;
  final bool selected;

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
      onSelected: (_) {},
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

