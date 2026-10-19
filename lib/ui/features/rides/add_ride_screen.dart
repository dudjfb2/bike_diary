import 'package:flutter/material.dart';
import '../../../data/models/ride.dart';
import '../../../data/repositories/rides_repository.dart';
import '../../core/widgets/widgets.dart';

/// Screen 6 — Add / Edit Ride (FR-07, створення).
///
/// Opens as a new screen to create a new route entry and save it
/// into the in-memory rides collection.
class AddRideScreen extends StatefulWidget {
  const AddRideScreen({super.key});

  @override
  State<AddRideScreen> createState() => _AddRideScreenState();
}

class _AddRideScreenState extends State<AddRideScreen> {
  final _titleController = TextEditingController(text: 'Новий маршрут');
  final _dateController = TextEditingController(text: '19.10.2026');
  final _distanceController = TextEditingController(text: '15.5');
  final _durationController = TextEditingController(text: '0:45');
  final _bikeController = TextEditingController(text: 'Trek Marlin 7');
  final _noteController = TextEditingController(text: 'Сухо, комфортний темп');

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _distanceController.dispose();
    _durationController.dispose();
    _bikeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _saveRide() {
    final title = _titleController.text.trim().isEmpty
        ? 'Поїздка'
        : _titleController.text.trim();
    final date = _dateController.text.trim().isEmpty
        ? '19.10.2026'
        : _dateController.text.trim();
    final distance = double.tryParse(
          _distanceController.text.trim().replaceAll(',', '.'),
        ) ??
        10.0;
    final duration = _durationController.text.trim().isEmpty
        ? '0:30'
        : _durationController.text.trim();
    final bike = _bikeController.text.trim().isEmpty
        ? 'Trek Marlin 7'
        : _bikeController.text.trim();
    final note = _noteController.text.trim();

    final newRide = Ride(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      subtitle: '$bike · $date',
      date: date,
      distanceKm: distance,
      duration: duration,
      bike: bike,
      note: note,
      isFavorite: false,
    );

    // Додаємо новий маршрут до колекції
    RidesRepository.instance.addRide(newRide);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Маршрут "$title" успішно збережено в історію!'),
        duration: const Duration(seconds: 2),
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Нова поїздка'),
        leading: const BackButton(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Назва',
                hint: 'Наприклад: Ранкова поїздка',
                controller: _titleController,
                prefixIcon: const Icon(Icons.directions_bike_outlined),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Дата',
                hint: '25.09.2026',
                controller: _dateController,
                prefixIcon: const Icon(Icons.calendar_today_outlined),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Відстань, км',
                      hint: '24.6',
                      controller: _distanceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      prefixIcon: const Icon(Icons.route_outlined),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Тривалість',
                      hint: '1:12',
                      controller: _durationController,
                      prefixIcon: const Icon(Icons.timer_outlined),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Велосипед',
                hint: 'Trek Marlin 7',
                controller: _bikeController,
                prefixIcon: const Icon(Icons.pedal_bike_outlined),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Нотатка',
                hint: 'Сухо, +14 °C',
                controller: _noteController,
                prefixIcon: const Icon(Icons.note_alt_outlined),
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                label: 'Зберегти',
                onPressed: _saveRide,
              ),
              const SizedBox(height: 12),
              GhostButton(
                label: 'Скасувати',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
