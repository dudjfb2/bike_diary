import 'package:flutter/material.dart';
import '../../../data/models/ride.dart';
import '../../../data/repositories/rides_repository.dart';
import '../../core/widgets/widgets.dart';
import 'add_ride_screen.dart';

/// Screen 5 & 18 — Rides list and history (FR-07, FR-14, FR-15).
///
/// Displays the reactive collection of rides saved in memory.
class RidesScreen extends StatefulWidget {
  const RidesScreen({super.key});

  @override
  State<RidesScreen> createState() => _RidesScreenState();
}

class _RidesScreenState extends State<RidesScreen> {
  int _selectedFilterIndex = 0;
  static const List<String> _filters = ['Усі', 'Тиждень', 'Місяць'];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: RidesRepository.instance,
      builder: (context, _) {
        final rides = RidesRepository.instance.rides;

        return Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Filter chips row
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(_filters.length, (index) {
                      final isSelected = index == _selectedFilterIndex;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(_filters[index]),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() => _selectedFilterIndex = index);
                          },
                          showCheckmark: false,
                          backgroundColor: colorScheme.surface,
                          selectedColor: colorScheme.primaryContainer,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? colorScheme.onPrimaryContainer
                                : colorScheme.onSurfaceVariant,
                            fontWeight: isSelected
                                ? FontWeight.w500
                                : FontWeight.normal,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                              color: isSelected
                                  ? colorScheme.primaryContainer
                                  : colorScheme.outline,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 12),

                // Rides count & summary label
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Історія поїздок (${rides.length})',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    Text(
                      'Всього: ${RidesRepository.instance.totalDistanceKm.toStringAsFixed(1).replaceAll('.', ',')} км',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Rides list
                Expanded(
                  child: rides.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.directions_bike_outlined,
                                size: 56,
                                color: colorScheme.outline,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Історія поїздок порожня',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              GhostButton(
                                label: 'Додати першу поїздку',
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const AddRideScreen(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          itemCount: rides.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final ride = rides[index];
                            return _RideListItem(ride: ride);
                          },
                        ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            tooltip: 'Нова поїздка',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddRideScreen()),
              );
            },
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}

class _RideListItem extends StatelessWidget {
  const _RideListItem({required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InfoCard(
      title: ride.title,
      subtitle: '${ride.subtitle} · ${ride.formattedSummary}',
      icon: Icons.directions_bike,
      outlined: false,
      trailing: IconButton(
        icon: Icon(
          ride.isFavorite ? Icons.star : Icons.star_border,
          color: ride.isFavorite ? colorScheme.primary : colorScheme.outline,
        ),
        onPressed: () {
          RidesRepository.instance.toggleFavorite(ride.id);
        },
      ),
    );
  }
}
