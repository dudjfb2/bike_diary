import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/bike.dart';
import '../../../providers/bikes_provider.dart';
import '../../../providers/service_provider.dart';
import '../../core/widgets/widgets.dart';
import 'bike_form_screen.dart';

/// Екран деталей велосипеда та історії його обслуговування.
/// Задовольняє вимоги ЛР №5 (п. 1.2, 2.2):
/// - Детальний перегляд характеристик велосипеда
/// - Перегляд пов'язаних записів ТО
/// - Можливість зробити основним, редагувати або видалити
class BikeDetailsScreen extends StatelessWidget {
  const BikeDetailsScreen({super.key, required this.bikeId});

  final String bikeId;

  void _confirmDelete(BuildContext context, Bike bike) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Видалити велосипед?'),
        content: Text('Ви впевнені, що хочете видалити «${bike.name}» із гаража?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () {
              context.read<BikesProvider>().deleteBike(bike.id);
              Navigator.of(dialogCtx).pop();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Велосипед «${bike.name}» видалено'),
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

    return Consumer<BikesProvider>(
      builder: (context, bikesProvider, _) {
        final bike = bikesProvider.findById(bikeId);

        if (bike == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Велосипед')),
            body: const Center(child: Text('Велосипед не знайдено або його було видалено.')),
          );
        }

        // Отримуємо записи ТО для цього велосипеда
        final allRecords = context.watch<ServiceProvider>().allRecords;
        final bikeServiceRecords = allRecords.where((r) => r.bikeId == bike.id).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(bike.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Редагувати',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BikeFormScreen(bikeToEdit: bike),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Видалити',
                onPressed: () => _confirmDelete(context, bike),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Фото велосипеда на всю ширину
                SizedBox(
                  height: 220,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        bike.photoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: colorScheme.surfaceContainerHighest,
                          child: Icon(Icons.directions_bike, size: 72, color: colorScheme.outline),
                        ),
                      ),
                      if (bike.isPrimary)
                        Positioned(
                          top: 16,
                          left: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.check_circle, size: 16, color: Colors.white),
                                SizedBox(width: 6),
                                Text(
                                  'Основний велосипед',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Назва та модель
                      Text(
                        bike.name,
                        style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${bike.type} · ${bike.model}',
                        style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),

                      // Картка пробігу та сервісу
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                Text(
                                  'Загальний пробіг',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSecondaryContainer.withValues(alpha: 0.8),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${bike.mileageKm.toStringAsFixed(0)} км',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onSecondaryContainer,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              height: 36,
                              width: 1,
                              color: colorScheme.outlineVariant,
                            ),
                            Column(
                              children: [
                                Text(
                                  'ТО через',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSecondaryContainer.withValues(alpha: 0.8),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${bike.kmUntilService.toStringAsFixed(0)} км',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: bike.needsServiceSoon
                                        ? Colors.red
                                        : colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Кнопка «Зробити основним» (якщо не основний)
                      if (!bike.isPrimary)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.star_outline),
                            label: const Text('Зробити основним велосипедом'),
                            onPressed: () {
                              bikesProvider.setPrimary(bike.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('«${bike.name}» тепер основний велосипед'),
                                  backgroundColor: Colors.teal,
                                ),
                              );
                            },
                          ),
                        ),

                      // Технічні характеристики та комплектація
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Комплектація та нотатки',
                              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              bike.notes.isNotEmpty
                                  ? bike.notes
                                  : 'Опис комплектації не додано.',
                              style: textTheme.bodyMedium,
                            ),
                            const Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Дата придбання:', style: textTheme.bodySmall),
                                Text(bike.purchaseDate, style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Розділ пов'язаних записів ТО
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Історія ТО для цього байка (${bikeServiceRecords.length})',
                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (bikeServiceRecords.isEmpty)
                        Text(
                          'Записів обслуговування для цього велосипеда ще немає.',
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                        )
                      else
                        ...bikeServiceRecords.map(
                          (rec) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: InfoCard(
                              title: rec.title,
                              subtitle: '${rec.date} · ${rec.costUah.toStringAsFixed(0)} ₴ · ${rec.isCompleted ? "Виконано" : "Заплановано"}',
                              icon: Icons.build_outlined,
                              outlined: true,
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),

                      // Дії
                      Row(
                        children: [
                          Expanded(
                            child: PrimaryButton(
                              label: 'Редагувати',
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => BikeFormScreen(bikeToEdit: bike),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DestructiveButton(
                              label: 'Видалити',
                              onPressed: () => _confirmDelete(context, bike),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

