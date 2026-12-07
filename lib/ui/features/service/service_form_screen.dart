import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/service_record.dart';
import '../../../data/services/analytics_service.dart';
import '../../../providers/bikes_provider.dart';
import '../../../providers/service_provider.dart';
import '../../core/validators.dart';
import '../../core/widgets/widgets.dart';

/// Екран 11 — Запис про обслуговування (FR-09, створення, оновлення).
/// Задовольняє вимоги ЛР №5 (п. 1.2, 2.2, 3.4):
/// - Створення нового запису або редагування існуючого
/// - Валідація полів
/// - Оновлення стану через [ServiceProvider]
class ServiceFormScreen extends StatefulWidget {
  const ServiceFormScreen({super.key, this.recordToEdit});

  final ServiceRecord? recordToEdit;

  bool get isEditing => recordToEdit != null;

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _dateController;
  late final TextEditingController _costController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _nextDueController;

  String _selectedServiceType = 'Ланцюг';
  String _selectedBikeName = 'Trek Marlin 7';
  String _selectedBikeId = 'bike_1';
  bool _isCompleted = false;
  bool _isLoading = false;

  static const List<String> _serviceTypes = [
    'Ланцюг',
    'Гальма',
    'Трансмісія',
    'Вилка/Амортизатор',
    'Колеса/Покришки',
    'Каретка/Педалі',
    'Повне ТО',
  ];

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreenView(
      widget.isEditing ? 'EditServiceScreen' : 'AddServiceScreen',
    );

    final r = widget.recordToEdit;
    _titleController = TextEditingController(text: r?.title ?? '');
    _dateController = TextEditingController(text: r?.date ?? _formatCurrentDate());
    _costController = TextEditingController(
      text: r != null ? r.costUah.toStringAsFixed(0) : '0',
    );
    _descriptionController = TextEditingController(text: r?.description ?? '');
    _nextDueController = TextEditingController(text: r?.nextDueDate ?? '');

    if (r != null) {
      _selectedServiceType = r.serviceType;
      _selectedBikeName = r.bikeName;
      _selectedBikeId = r.bikeId;
      _isCompleted = r.isCompleted;
    }
  }

  static String _formatCurrentDate() {
    final now = DateTime.now();
    final d = now.day.toString().padLeft(2, '0');
    final m = now.month.toString().padLeft(2, '0');
    return '$d.$m.${now.year}';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _costController.dispose();
    _descriptionController.dispose();
    _nextDueController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      final d = picked.day.toString().padLeft(2, '0');
      final m = picked.month.toString().padLeft(2, '0');
      setState(() {
        _dateController.text = '$d.$m.${picked.year}';
      });
    }
  }

  Future<void> _saveRecord() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    final cost = double.tryParse(_costController.text.trim().replaceAll(',', '.')) ?? 0.0;

    final record = ServiceRecord(
      id: widget.isEditing
          ? widget.recordToEdit!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      bikeId: _selectedBikeId,
      bikeName: _selectedBikeName,
      title: _titleController.text.trim(),
      serviceType: _selectedServiceType,
      date: _dateController.text.trim(),
      costUah: cost,
      description: _descriptionController.text.trim(),
      isCompleted: _isCompleted,
      nextDueDate: _nextDueController.text.trim(),
    );

    final provider = context.read<ServiceProvider>();
    if (widget.isEditing) {
      provider.updateRecord(record);
    } else {
      provider.addRecord(record);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.isEditing
              ? 'Запис ТО «${record.title}» оновлено!'
              : 'Запис ТО «${record.title}» додано!',
        ),
        backgroundColor: Colors.teal,
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final titleText = widget.isEditing ? 'Редагувати ТО' : 'Новий запис ТО';
    final bikes = context.watch<BikesProvider>().bikes;

    return Scaffold(
      appBar: AppBar(
        title: Text(titleText),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Назва роботи
              AppFormField(
                label: 'Назва роботи *',
                controller: _titleController,
                hintText: 'наприклад, Заміна гальмівних колодок',
                prefixIcon: const Icon(Icons.build_outlined),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Введіть назву робіт';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Вибір велосипеда
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Велосипед *',
                  prefixIcon: const Icon(Icons.directions_bike),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                initialValue: bikes.any((b) => b.name == _selectedBikeName)
                    ? _selectedBikeName
                    : (bikes.isNotEmpty ? bikes.first.name : _selectedBikeName),
                items: bikes.map((b) {
                  return DropdownMenuItem<String>(
                    value: b.name,
                    child: Text(b.name),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedBikeName = val;
                      final bike = bikes.firstWhere((b) => b.name == val);
                      _selectedBikeId = bike.id;
                    });
                  }
                },
              ),
              const SizedBox(height: 14),

              // Вузол / Тип сервісу
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Вузол обслуговування *',
                  prefixIcon: const Icon(Icons.category_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                initialValue: _selectedServiceType,
                items: _serviceTypes.map((type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedServiceType = val);
                  }
                },
              ),
              const SizedBox(height: 14),

              // Вартість та Дата
              Row(
                children: [
                  Expanded(
                    child: AppFormField(
                      label: 'Вартість (₴)',
                      controller: _costController,
                      prefixIcon: const Icon(Icons.payments_outlined),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: Validators.positiveNumber,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppFormField(
                      label: 'Дата запису *',
                      controller: _dateController,
                      prefixIcon: const Icon(Icons.calendar_today_outlined),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.date_range),
                        onPressed: _pickDate,
                      ),
                      validator: (val) =>
                          (val == null || val.trim().isEmpty) ? 'Оберіть дату' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Очікуваний термін / пробіг для наступного ТО
              AppFormField(
                label: 'Термін виконання / пробіг',
                controller: _nextDueController,
                hintText: 'наприклад, через 300 км або до 15.11',
                prefixIcon: const Icon(Icons.alarm),
              ),
              const SizedBox(height: 14),

              // Опис деталей
              AppFormField(
                label: 'Детальний опис робіт та запчастин',
                controller: _descriptionController,
                hintText: 'Модель колодок, тип мастила, зауваження механіка...',
                prefixIcon: const Icon(Icons.description_outlined),
                maxLines: 3,
              ),
              const SizedBox(height: 14),

              // Чекбокс: Чи вже виконано
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Роботу вже виконано'),
                subtitle: const Text('Позначте, якщо ТО вже зроблено та оплачено'),
                value: _isCompleted,
                onChanged: (val) {
                  setState(() => _isCompleted = val ?? false);
                },
              ),
              const SizedBox(height: 20),

              // Кнопка збереження
              PrimaryButton(
                label: widget.isEditing ? 'Зберегти зміни' : 'Додати запис ТО',
                isLoading: _isLoading,
                onPressed: _saveRecord,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
