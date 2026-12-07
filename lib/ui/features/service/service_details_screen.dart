import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/service_record.dart';
import '../../../providers/service_provider.dart';
import '../../core/widgets/widgets.dart';
import 'service_form_screen.dart';

/// Екран деталей запису обслуговування (ТО) та видалення.
/// Задовольняє вимоги ЛР №5 (п. 1.2, 2.2):
/// - Перегляд деталей запису сервісу
/// - Перехід до редагування
/// - Видалення запису
class ServiceDetailsScreen extends StatelessWidget {
  const ServiceDetailsScreen({super.key, required this.recordId});

  final String recordId;

  void _confirmDelete(BuildContext context, ServiceRecord record) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Видалити запис ТО?'),
        content: Text('Ви впевнені, що хочете видалити «${record.title}»?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () {
              context.read<ServiceProvider>().deleteRecord(record.id);
              Navigator.of(dialogCtx).pop();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Запис «${record.title}» видалено'),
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

    return Consumer<ServiceProvider>(
      builder: (context, provider, _) {
        final record = provider.findById(recordId);

        if (record == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Обслуговування')),
            body: const Center(child: Text('Запис не знайдено або видалено.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Деталі обслуговування'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Редагувати',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ServiceFormScreen(recordToEdit: record),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Видалити',
                onPressed: () => _confirmDelete(context, record),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Статусна картка
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: record.isCompleted
                        ? Colors.teal.shade50
                        : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: record.isCompleted ? Colors.teal : Colors.orange,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        record.isCompleted ? Icons.check_circle : Icons.pending_actions,
                        color: record.isCompleted ? Colors.teal : Colors.orange.shade800,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.isCompleted ? 'Роботу виконано' : 'Заплановане ТО',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: record.isCompleted
                                    ? Colors.teal.shade900
                                    : Colors.orange.shade900,
                              ),
                            ),
                            Text(
                              record.isCompleted
                                  ? 'Дата завершення: ${record.date}'
                                  : 'Очікуваний термін: ${record.nextDueDate.isNotEmpty ? record.nextDueDate : record.date}',
                              style: textTheme.bodySmall?.copyWith(
                                color: record.isCompleted
                                    ? Colors.teal.shade800
                                    : Colors.orange.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: record.isCompleted,
                        onChanged: (_) {
                          provider.toggleCompleted(record.id);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Назва та вартість
                Text(
                  record.title,
                  style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                // Інформаційні блоки: Велосипед, Вузол, Вартість
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        context,
                        icon: Icons.directions_bike,
                        label: 'Велосипед',
                        value: record.bikeName,
                      ),
                      const Divider(height: 18),
                      _buildInfoRow(
                        context,
                        icon: Icons.build_outlined,
                        label: 'Вузол обслуговування',
                        value: record.serviceType,
                      ),
                      const Divider(height: 18),
                      _buildInfoRow(
                        context,
                        icon: Icons.payments_outlined,
                        label: 'Вартість робіт/деталей',
                        value: '${record.costUah.toStringAsFixed(0)} ₴',
                        highlight: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Опис та регламент робіт
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.description_outlined, size: 20, color: colorScheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Опис та регламент',
                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        record.description.isNotEmpty
                            ? record.description
                            : 'Детальний опис для цього запису відсутній.',
                        style: textTheme.bodyMedium,
                      ),
                    ],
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
                              builder: (_) => ServiceFormScreen(recordToEdit: record),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DestructiveButton(
                        label: 'Видалити',
                        onPressed: () => _confirmDelete(context, record),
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

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    bool highlight = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: colorScheme.primary),
        const SizedBox(width: 10),
        Text(label, style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
        const Spacer(),
        Text(
          value,
          style: textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: highlight ? colorScheme.primary : colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

