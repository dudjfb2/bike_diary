import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/ride.dart';
import '../../../providers/rides_provider.dart';
import '../../core/widgets/widgets.dart';
import 'ride_form_screen.dart';

/// Екран 7 — Деталі поїздки та видалення (FR-07, видалення).
/// Задовольняє вимоги ЛР №5 (п. 1.2, 2.2):
/// - Повний перегляд усіх характеристик поїздки
/// - Можливість переходу до редагування
/// - Можливість видалення об'єкту з колекції через Provider
class RideDetailsScreen extends StatelessWidget {
  const RideDetailsScreen({super.key, required this.rideId});

  final String rideId;

  void _confirmDelete(BuildContext context, Ride ride) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Видалити поїздку?'),
        content: Text('Ви впевнені, що хочете видалити поїздку «${ride.title}»? Цю дію неможливо скасувати.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () {
              context.read<RidesProvider>().deleteRide(ride.id);
              Navigator.of(dialogCtx).pop(); // закриваємо діалог
              Navigator.of(context).pop(); // повертаємося до списку
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Поїздку «${ride.title}» видалено'),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
            },
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Consumer<RidesProvider>(
      builder: (context, provider, _) {
        final ride = provider.findById(rideId);

        if (ride == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Поїздка')),
            body: const Center(child: Text('Поїздку не знайдено або її було видалено.')),
          );
        }

        // Розрахунок середньої швидкості: distanceKm / duration in hours
        double avgSpeed = 0.0;
        final parts = ride.duration.split(':');
        if (parts.length == 2) {
          final hours = double.tryParse(parts[0]) ?? 0;
          final mins = double.tryParse(parts[1]) ?? 0;
          final totalHours = hours + (mins / 60);
          if (totalHours > 0) {
            avgSpeed = ride.distanceKm / totalHours;
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(ride.title),
            actions: [
              IconButton(
                icon: Icon(
                  ride.isFavorite ? Icons.star : Icons.star_border,
                  color: ride.isFavorite ? colorScheme.primary : null,
                ),
                tooltip: 'Улюблене',
                onPressed: () => provider.toggleFavorite(ride.id),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Редагувати',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => RideFormScreen(rideToEdit: ride),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Видалити',
                onPressed: () => _confirmDelete(context, ride),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Головна картка з ключовими показниками
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            ride.date,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSecondaryContainer.withValues(alpha: 0.8),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.directions_bike, size: 16, color: colorScheme.primary),
                                const SizedBox(width: 6),
                                Text(
                                  ride.bike,
                                  style: textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${ride.distanceKm.toStringAsFixed(1).replaceAll('.', ',')} км',
                        style: textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                      Text(
                        ride.subtitle,
                        style: textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSecondaryContainer.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Сітка показників: Тривалість, Сер. швидкість, Темп
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.timer_outlined,
                        label: 'Тривалість',
                        value: '${ride.duration} год',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.speed_outlined,
                        label: 'Сер. швидкість',
                        value: '${avgSpeed.toStringAsFixed(1)} км/год',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Картка з нотатками та погодою
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.notes_outlined, size: 20, color: colorScheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Нотатки та умови',
                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ride.note.isNotEmpty
                            ? ride.note
                            : 'Користувач не залишив додаткових нотаток до цієї поїздки.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: ride.note.isNotEmpty ? colorScheme.onSurface : colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Заглушка інтеграції з мапою (як зазначено в п. 2 вимог ЛР №5)
                Container(
                  height: 140,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outlineVariant, style: BorderStyle.solid),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.map_outlined, size: 36, color: colorScheme.outline),
                        const SizedBox(height: 8),
                        Text(
                          'GPS-трек маршруту (заглушка)',
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Кнопки дій
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: 'Редагувати',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => RideFormScreen(rideToEdit: ride),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DestructiveButton(
                        label: 'Видалити',
                        onPressed: () => _confirmDelete(context, ride),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: colorScheme.primary),
              const SizedBox(width: 6),
              Text(label, style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

