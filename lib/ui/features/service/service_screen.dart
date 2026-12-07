import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/service_record.dart';
import '../../../data/services/analytics_service.dart';
import '../../../providers/service_provider.dart';
import 'service_details_screen.dart';
import 'service_form_screen.dart';

/// Екран 10 — Журнал обслуговування (FR-09, FR-12).
/// Задовольняє вимоги ЛР №5 (п. 1.1, 2.1, 3.3):
/// - Вкладка 2 «Сервіс» на головному екрані
/// - Реалізація через [CustomScrollView] та [SliverList]
/// - Фільтрація (Усі, Заплановані, Виконані)
/// - Керування станом через [ServiceProvider]
class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});

  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreenView('ServiceScreen');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Consumer<ServiceProvider>(
      builder: (context, provider, _) {
        final items = provider.items;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // Верхня зведена інформаційна картка (SliverToBoxAdapter)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Картка зведеної статистики ТО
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
                                  'Загальні витрати',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSecondaryContainer.withValues(alpha: 0.8),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${provider.totalSpentUah.toStringAsFixed(0)} ₴',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onSecondaryContainer,
                                  ),
                                ),
                                if (provider.totalPlannedUah > 0)
                                  Text(
                                    'в плані: ${provider.totalPlannedUah.toStringAsFixed(0)} ₴',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSecondaryContainer.withValues(alpha: 0.65),
                                      fontSize: 10,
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
                                  'Заплановано ТО',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSecondaryContainer.withValues(alpha: 0.8),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${provider.pendingCount}',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: provider.pendingCount > 0
                                        ? Colors.orange.shade800
                                        : colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Рядок фільтрів
                      Row(
                        children: [
                          _buildFilterChip(
                            label: 'Усі (${provider.allRecords.length})',
                            selected: provider.currentFilter == ServiceFilter.all,
                            onSelected: () => provider.setFilter(ServiceFilter.all),
                            colorScheme: colorScheme,
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            label: 'Заплановані (${provider.pendingCount})',
                            selected: provider.currentFilter == ServiceFilter.planned,
                            onSelected: () => provider.setFilter(ServiceFilter.planned),
                            colorScheme: colorScheme,
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            label: 'Виконані',
                            selected: provider.currentFilter == ServiceFilter.completed,
                            onSelected: () => provider.setFilter(ServiceFilter.completed),
                            colorScheme: colorScheme,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),

              // Список записів сервісу через SliverList
              if (items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.build_circle_outlined, size: 56, color: colorScheme.outline),
                        const SizedBox(height: 12),
                        Text(
                          'Записів обслуговування не знайдено',
                          style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.tonal(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const ServiceFormScreen()),
                            );
                          },
                          child: const Text('Додати запис ТО'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final record = items[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: _ServiceCard(
                            record: record,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ServiceDetailsScreen(recordId: record.id),
                                ),
                              );
                            },
                          ),
                        );
                      },
                      childCount: items.length,
                    ),
                  ),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            icon: const Icon(Icons.add),
            label: const Text('Нове ТО'),
            tooltip: 'Додати запис обслуговування',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ServiceFormScreen()),
              );
            },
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

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.record, required this.onTap});

  final ServiceRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      color: record.isCompleted
          ? colorScheme.surface
          : colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Чекбокс виконання
              IconButton(
                icon: Icon(
                  record.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: record.isCompleted ? Colors.teal : colorScheme.outline,
                  size: 26,
                ),
                tooltip: record.isCompleted ? 'Виконано' : 'Позначити виконаним',
                onPressed: () {
                  context.read<ServiceProvider>().toggleCompleted(record.id);
                },
              ),
              const SizedBox(width: 8),

              // Основний контент
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Бейдж типу сервісу
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            record.serviceType,
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        // Вартість
                        Text(
                          '${record.costUah.toStringAsFixed(0)} ₴',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      record.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: record.isCompleted ? TextDecoration.lineThrough : null,
                        color: record.isCompleted ? colorScheme.outline : colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.directions_bike, size: 14, color: colorScheme.outline),
                        const SizedBox(width: 4),
                        Text(
                          record.bikeName,
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.event_outlined, size: 14, color: colorScheme.outline),
                        const SizedBox(width: 4),
                        Text(
                          record.date,
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                    if (!record.isCompleted && record.nextDueDate.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            const Icon(Icons.alarm, size: 14, color: Colors.orange),
                            const SizedBox(width: 4),
                            Text(
                              'Термін: ${record.nextDueDate}',
                              style: textTheme.bodySmall?.copyWith(
                                color: Colors.orange.shade800,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

