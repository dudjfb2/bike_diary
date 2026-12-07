import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../providers/media_upload_provider.dart';
import '../../../data/models/bike.dart';
import '../../../data/services/analytics_service.dart';
import '../../../providers/bikes_provider.dart';
import '../../core/validators.dart';
import '../../core/widgets/widgets.dart';

/// Екран 9 — Додавання / редагування велосипеда з фото (FR-08, FR-10).
/// Задовольняє вимоги ЛР №5 (п. 1.2, 2.2, 3.4):
/// - Додавання нового або редагування існуючого велосипеда
/// - Вибір та попередній перегляд фотокартки
/// - Керування станом через [BikesProvider]
class BikeFormScreen extends StatefulWidget {
  const BikeFormScreen({super.key, this.bikeToEdit});

  final Bike? bikeToEdit;

  bool get isEditing => bikeToEdit != null;

  @override
  State<BikeFormScreen> createState() => _BikeFormScreenState();
}

class _BikeFormScreenState extends State<BikeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _modelController;
  late final TextEditingController _mileageController;
  late final TextEditingController _serviceKmController;
  late final TextEditingController _photoUrlController;
  late final TextEditingController _dateController;
  late final TextEditingController _notesController;

  final String _draftId = DateTime.now().millisecondsSinceEpoch.toString();
  String _selectedType = 'Гірський (MTB)';
  bool _isPrimary = false;
  bool _isLoading = false;

  static const List<String> _bikeTypes = [
    'Гірський (MTB)',
    'Гравійний (Gravel)',
    'Шосейний (Road)',
    'Міський (City)',
    'Електробайк (E-Bike)',
    'BMX / Dirt',
  ];

  static const List<String> _presetBikePhotos = [
    'https://images.unsplash.com/photo-1485965120184-e220f721d03e?w=600',
    'https://images.unsplash.com/photo-1532298229144-0ec0c57515c7?w=600',
    'https://images.unsplash.com/photo-1507035895480-2b3156c31fc8?w=600',
    'https://images.unsplash.com/photo-1576435728678-68d0fbf94e91?w=600',
  ];

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreenView(
      widget.isEditing ? 'EditBikeScreen' : 'AddBikeScreen',
    );

    final b = widget.bikeToEdit;
    _nameController = TextEditingController(text: b?.name ?? '');
    _modelController = TextEditingController(text: b?.model ?? '');
    _mileageController = TextEditingController(
      text: b != null ? b.mileageKm.toStringAsFixed(0) : '0',
    );
    _serviceKmController = TextEditingController(
      text: b != null ? b.nextServiceKm.toStringAsFixed(0) : '500',
    );
    _photoUrlController = TextEditingController(
      text: b?.photoUrl ?? _presetBikePhotos.first,
    );
    _dateController = TextEditingController(
      text: b?.purchaseDate ?? _formatCurrentDate(),
    );
    _notesController = TextEditingController(text: b?.notes ?? '');

    if (b != null) {
      _selectedType = b.type;
      _isPrimary = b.isPrimary;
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
    _nameController.dispose();
    _modelController.dispose();
    _mileageController.dispose();
    _serviceKmController.dispose();
    _photoUrlController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Вибір зображення та завантаження у Firebase Storage через
  /// [MediaUploadProvider]; отримане посилання підставляється у форму.
  Future<void> _pickAndUploadPhoto(ImageSource source) async {
    final media = context.read<MediaUploadProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    final bikeId = widget.isEditing ? widget.bikeToEdit!.id : _draftId;
    final url = await media.uploadBikePhoto(bikeId, bytes);
    if (!mounted) return;
    if (url != null) {
      setState(() => _photoUrlController.text = url);
      messenger.showSnackBar(
        const SnackBar(content: Text('Фото завантажено в хмарне сховище')),
      );
    }
  }

  Future<void> _saveBike() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    final mileage = double.tryParse(_mileageController.text.trim()) ?? 0.0;
    final nextService = double.tryParse(_serviceKmController.text.trim()) ?? (mileage + 500);

    final bike = Bike(
      id: widget.isEditing ? widget.bikeToEdit!.id : _draftId,
      name: _nameController.text.trim(),
      model: _modelController.text.trim().isNotEmpty ? _modelController.text.trim() : 'Стандартна',
      type: _selectedType,
      mileageKm: mileage,
      nextServiceKm: nextService,
      photoUrl: _photoUrlController.text.trim().isNotEmpty
          ? _photoUrlController.text.trim()
          : _presetBikePhotos.first,
      purchaseDate: _dateController.text.trim(),
      isPrimary: _isPrimary,
      notes: _notesController.text.trim(),
    );

    final provider = context.read<BikesProvider>();
    if (widget.isEditing) {
      provider.updateBike(bike);
    } else {
      provider.addBike(bike);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.isEditing
              ? 'Велосипед «${bike.name}» оновлено!'
              : 'Велосипед «${bike.name}» додано в гараж!',
        ),
        backgroundColor: Colors.teal,
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final titleText = widget.isEditing ? 'Редагувати велосипед' : 'Новий велосипед';
    final colorScheme = Theme.of(context).colorScheme;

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
              // Прев'ю фото велосипеда
              Container(
                height: 160,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.network(
                  _photoUrlController.text.trim(),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.directions_bike, size: 48, color: colorScheme.outline),
                          const SizedBox(height: 6),
                          Text('Прев\'ю фотокартки', style: TextStyle(color: colorScheme.outline)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Швидкий вибір із готових фото
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _presetBikePhotos.map((url) {
                    final isSelected = _photoUrlController.text == url;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _photoUrlController.text = url);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.network(url, fit: BoxFit.cover),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // Завантаження власного фото у Firebase Storage
              Consumer<MediaUploadProvider>(
                builder: (context, media, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      onPressed: media.isUploading
                          ? null
                          : () => _pickAndUploadPhoto(ImageSource.gallery),
                      icon: const Icon(Icons.cloud_upload_outlined),
                      label: const Text('Завантажити фото з галереї'),
                    ),
                    if (media.isUploading) ...[
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: media.progress > 0 ? media.progress : null,
                      ),
                    ],
                    if (media.status == UploadStatus.error)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          media.errorMessage ?? 'Помилка завантаження',
                          style: TextStyle(color: colorScheme.error),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Посилання на фото (URL)
              AppFormField(
                label: 'Посилання на фото (HTTPS URL)',
                controller: _photoUrlController,
                hintText: 'https://...',
                prefixIcon: const Icon(Icons.image_outlined),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 14),

              // Назва велосипеда (Бренд / Модель)
              AppFormField(
                label: 'Назва та бренд *',
                controller: _nameController,
                hintText: 'наприклад, Trek Marlin 7',
                prefixIcon: const Icon(Icons.directions_bike),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Введіть назву велосипеда';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Модельний рік або модифікація
              AppFormField(
                label: 'Модифікація / Рік / Колір',
                controller: _modelController,
                hintText: 'наприклад, 2023 Matte Nautical Navy',
                prefixIcon: const Icon(Icons.info_outline),
              ),
              const SizedBox(height: 14),

              // Тип велосипеда
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Тип велосипеда *',
                  prefixIcon: const Icon(Icons.category_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                initialValue: _selectedType,
                items: _bikeTypes.map((type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedType = val);
                  }
                },
              ),
              const SizedBox(height: 14),

              // Пробіг та плановий поріг ТО
              Row(
                children: [
                  Expanded(
                    child: AppFormField(
                      label: 'Поточний пробіг (км)',
                      controller: _mileageController,
                      prefixIcon: const Icon(Icons.speed),
                      keyboardType: TextInputType.number,
                      validator: Validators.positiveNumber,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppFormField(
                      label: 'Наступне ТО на (км)',
                      controller: _serviceKmController,
                      prefixIcon: const Icon(Icons.build_circle_outlined),
                      keyboardType: TextInputType.number,
                      validator: Validators.positiveNumber,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Дата придбання
              AppFormField(
                label: 'Дата придбання',
                controller: _dateController,
                prefixIcon: const Icon(Icons.calendar_today_outlined),
              ),
              const SizedBox(height: 14),

              // Нотатки та комплектація
              AppFormField(
                label: 'Нотатки та встановлені апгрейди',
                controller: _notesController,
                hintText: 'Опис гальм, перемикачів, типу покришок...',
                prefixIcon: const Icon(Icons.notes_outlined),
                maxLines: 3,
              ),
              const SizedBox(height: 14),

              // Чекбокс «Зробити основним»
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Зробити основним велосипедом'),
                subtitle: const Text('Використовуватиметься для нових поїздок за замовчуванням'),
                value: _isPrimary,
                onChanged: (val) {
                  setState(() => _isPrimary = val ?? false);
                },
              ),
              const SizedBox(height: 20),

              // Збереження
              PrimaryButton(
                label: widget.isEditing ? 'Зберегти зміни' : 'Додати велосипед',
                isLoading: _isLoading,
                onPressed: _saveBike,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
