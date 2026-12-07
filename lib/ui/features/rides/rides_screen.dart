import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/ride.dart';
import '../../../data/services/analytics_service.dart';
import '../../../providers/rides_provider.dart';
import '../../core/widgets/widgets.dart';
import 'ride_details_screen.dart';
import 'ride_form_screen.dart';

/// Екран 5 & 18 — Список поїздок та історія (FR-07, FR-14, FR-15).
/// Задовольняє вимоги ЛР №5 (п. 1.1, 2.1, 3.3):
/// - Використання ListView.separated
/// - Фільтрація (Усі, Улюблені, Тиждень, Місяць)
/// - Сортування (Дата, Дистанція, Назва)
/// - Керування станом через [RidesProvider]
class RidesScreen extends StatefulWidget {
  const RidesScreen({super.key});

  @override
  State<RidesScreen> createState() => _RidesScreenState();
}

class _RidesScreenState extends State<RidesScreen> {
  bool _isSearching = false;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreenView('RidesScreen');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Consumer<RidesProvider>(
      builder: (context, provider, _) {
        final items = provider.items;

        return Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Рядок пошуку (якщо активний)
                if (_isSearching)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: 'Пошук поїздки за назвою чи маршрутом...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            provider.setSearchQuery('');
                            setState(() => _isSearching = false);
                          },
                        ),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onChanged: (val) => provider.setSearchQuery(val),
                    ),
                  ),

                // Рядок фільтрів та сортування
                Row(
                  children: [
                    // Фільтри (ChoiceChips)
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip(
                              label: 'Усі',
                              selected: provider.currentFilter == RideFilter.all,
                              onSelected: () => provider.setFilter(RideFilter.all),
                              colorScheme: colorScheme,
                            ),
                            const SizedBox(width: 6),
                            _buildFilterChip(
                              label: '★ Улюблені',
                              selected: provider.currentFilter == RideFilter.favorites,
                              onSelected: () => provider.setFilter(RideFilter.favorites),
                              colorScheme: colorScheme,
                            ),
                            const SizedBox(width: 6),
                            _buildFilterChip(
                              label: 'Цього тижня',
                              selected: provider.currentFilter == RideFilter.week,
                              onSelected: () => provider.setFilter(RideFilter.week),
                              colorScheme: colorScheme,
                            ),
                            const SizedBox(width: 6),
                            _buildFilterChip(
                              label: 'За місяць',
                              selected: provider.currentFilter == RideFilter.month,
                              onSelected: () => provider.setFilter(RideFilter.month),
                              colorScheme: colorScheme,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Кнопка пошуку
                    IconButton(
                      icon: Icon(_isSearching ? Icons.search_off : Icons.search),
                      tooltip: 'Пошук',
                      onPressed: () {
                        setState(() {
                          _isSearching = !_isSearching;
                          if (!_isSearching) {
                            _searchController.clear();
                            provider.setSearchQuery('');
                          }
                        });
                      },
                    ),

                    // Меню сортування
                    PopupMenuButton<RideSort>(
                      icon: const Icon(Icons.sort),
                      tooltip: 'Сортування',
                      initialValue: provider.currentSort,
                      onSelected: (sort) => provider.setSort(sort),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: RideSort.dateDesc,
                          child: Text('За датою (найновіші)'),
                        ),
                        const PopupMenuItem(
                          value: RideSort.distanceDesc,
                          child: Text('За дистанцією (найдовші)'),
                        ),
                        const PopupMenuItem(
                          value: RideSort.titleAsc,
                          child: Text('За назвою (А-Я)'),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Інформаційний заголовок зі статистикою
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Знайдено: ${items.length}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    Text(
                      'Всього: ${provider.totalDistanceKm.toStringAsFixed(1).replaceAll('.', ',')} км',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Список поїздок (ListView.separated)
                Expanded(
                  child: items.isEmpty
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
                                'Поїздок не знайдено',
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              GhostButton(
                                label: 'Додати поїздку',
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const RideFormScreen(),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final ride = items[index];
                            return _RideListItem(
                              ride: ride,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => RideDetailsScreen(rideId: ride.id),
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
          floatingActionButton: FloatingActionButton(
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            tooltip: 'Нова поїздка',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RideFormScreen()),
              );
            },
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
    required ColorScheme colorScheme,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      backgroundColor: colorScheme.surface,
      selectedColor: colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: selected
            ? colorScheme.onPrimaryContainer
            : colorScheme.onSurfaceVariant,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected ? colorScheme.primary : colorScheme.outline,
        ),
      ),
    );
  }
}

class _RideListItem extends StatelessWidget {
  const _RideListItem({required this.ride, required this.onTap});

  final Ride ride;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InfoCard(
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
            context.read<RidesProvider>().toggleFavorite(ride.id);
          },
        ),
      ),
    );
  }
}
