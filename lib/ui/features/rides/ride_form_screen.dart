import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/ride.dart';
import '../../../data/services/analytics_service.dart';
import '../../../providers/rides_provider.dart';
import '../../core/validators.dart';
import '../../core/widgets/widgets.dart';

/// Екран 6 — Додавання / редагування поїздки (FR-07, створення, оновлення).
/// Задовольняє вимоги ЛР №5 (п. 1.2, 2.2, 3.4):
/// - Універсальна форма для створення та редагування
/// - Сувора валідація полів через [Validators]
/// - Оновлення стану через [RidesProvider]
class RideFormScreen extends StatefulWidget {
  const RideFormScreen({super.key, this.rideToEdit});

  final Ride? rideToEdit;

  bool get isEditing => rideToEdit != null;

  @override
  State<RideFormScreen> createState() => _RideFormScreenState();
}

class _RideFormScreenState extends State<RideFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _dateController;
  late final TextEditingController _distanceController;
  late final TextEditingController _durationHoursController;
  late final TextEditingController _durationMinutesController;
  late final TextEditingController _bikeController;
  late final TextEditingController _noteController;

  bool _isFavorite = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreenView(
      widget.isEditing ? 'EditRideScreen' : 'AddRideScreen',
    );

    final r = widget.rideToEdit;
    _titleController = TextEditingController(text: r?.title ?? '');
    _subtitleController = TextEditingController(text: r?.subtitle ?? '');
    _dateController = TextEditingController(
      text: r?.date ?? _formatCurrentDate(),
    );
    _distanceController = TextEditingController(
      text: r != null ? r.distanceKm.toString() : '',
    );

    String hours = '1';
    String mins = '00';
    if (r != null && r.duration.contains(':')) {
      final p = r.duration.split(':');
      hours = p[0];
      mins = p[1];
    }
    _durationHoursController = TextEditingController(text: hours);
    _durationMinutesController = TextEditingController(text: mins);

    _bikeController = TextEditingController(text: r?.bike ?? 'Trek Marlin 7');
    _noteController = TextEditingController(text: r?.note ?? '');
    _isFavorite = r?.isFavorite ?? false;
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
    _subtitleController.dispose();
    _dateController.dispose();
    _distanceController.dispose();
    _durationHoursController.dispose();
    _durationMinutesController.dispose();
    _bikeController.dispose();
    _noteController.dispose();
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

  Future<void> _saveRide() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    final distance = double.parse(_distanceController.text.trim().replaceAll(',', '.'));
    final hours = int.tryParse(_durationHoursController.text.trim()) ?? 0;
    final minutes = int.tryParse(_durationMinutesController.text.trim()) ?? 0;
    final formattedDuration = '$hours:${minutes.toString().padLeft(2, '0')}';

    final rideData = Ride(
      id: widget.isEditing ? widget.rideToEdit!.id : DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      subtitle: _subtitleController.text.trim().isNotEmpty
          ? _subtitleController.text.trim()
          : 'Міський маршрут',
      date: _dateController.text.trim(),
      distanceKm: distance,
      duration: formattedDuration,
      bike: _bikeController.text.trim().isNotEmpty
          ? _bikeController.text.trim()
          : 'Основний велосипед',
      note: _noteController.text.trim(),
      isFavorite: _isFavorite,
    );

    final provider = context.read<RidesProvider>();
    if (widget.isEditing) {
      provider.updateRide(rideData);
    } else {
      provider.addRide(rideData);
      await AnalyticsService.instance.logEvent(
        name: 'ride_added',
        parameters: {
          'ride_title': rideData.title,
          'distance_km': rideData.distanceKm,
          'duration_minutes': (hours * 60) + minutes,
        },
      );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.isEditing
              ? 'Поїздку «${rideData.title}» успішно оновлено!'
              : 'Поїздку «${rideData.title}» успішно додано!',
        ),
        backgroundColor: Colors.teal,
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final titleText = widget.isEditing ? 'Редагувати поїздку' : 'Нова поїздка';

    return Scaffold(
      appBar: AppBar(
        title: Text(titleText),
        actions: [
          IconButton(
            icon: Icon(_isFavorite ? Icons.star : Icons.star_border),
            tooltip: 'Додати в улюблені',
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Назва поїздки
              AppFormField(
                label: 'Назва поїздки *',
                controller: _titleController,
                hintText: 'наприклад, Ранковий заїзд у парк',
                prefixIcon: const Icon(Icons.title),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Введіть назву поїздки';
                  }
                  if (val.trim().length < 3) {
                    return 'Назва має містити щонайменше 3 символи';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Локація / Опис маршруту
              AppFormField(
                label: 'Маршрут / Локація',
                controller: _subtitleController,
                hintText: 'наприклад, Стрийський парк — Центр',
                prefixIcon: const Icon(Icons.place_outlined),
              ),
              const SizedBox(height: 14),

              // Дата поїздки
              AppFormField(
                label: 'Дата поїздки *',
                controller: _dateController,
                prefixIcon: const Icon(Icons.calendar_today_outlined),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.date_range),
                  onPressed: _pickDate,
                ),
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'Оберіть дату' : null,
              ),
              const SizedBox(height: 14),

              // Дистанція
              AppFormField(
                label: 'Дистанція (км) *',
                controller: _distanceController,
                hintText: 'наприклад, 24.5',
                prefixIcon: const Icon(Icons.route_outlined),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: Validators.positiveNumber,
              ),
              const SizedBox(height: 14),

              // Тривалість (Години та Хвилини)
              Row(
                children: [
                  Expanded(
                    child: AppFormField(
                      label: 'Години *',
                      controller: _durationHoursController,
                      prefixIcon: const Icon(Icons.timer_outlined),
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        final v = int.tryParse(val ?? '');
                        if (v == null || v < 0) return '>= 0';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppFormField(
                      label: 'Хвилини *',
                      controller: _durationMinutesController,
                      prefixIcon: const Icon(Icons.schedule),
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        final v = int.tryParse(val ?? '');
                        if (v == null || v < 0 || v >= 60) return '0..59';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Велосипед
              AppFormField(
                label: 'Велосипед',
                controller: _bikeController,
                hintText: 'наприклад, Trek Marlin 7',
                prefixIcon: const Icon(Icons.directions_bike),
              ),
              const SizedBox(height: 14),

              // Нотатки
              AppFormField(
                label: 'Нотатки (погода, самопочуття)',
                controller: _noteController,
                hintText: 'Сонячно, легкий попутний вітер...',
                prefixIcon: const Icon(Icons.notes_outlined),
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Кнопка збереження
              PrimaryButton(
                label: widget.isEditing ? 'Зберегти зміни' : 'Зберегти поїздку',
                isLoading: _isLoading,
                onPressed: _saveRide,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

