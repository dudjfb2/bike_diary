/// Модель даних для представлення велосипеда в системі.
class Bike {
  final String id;
  final String name;
  final String model;
  final String type; // Гірський (MTB), Шосейний, Гравійний, Міський
  final double mileageKm;
  final double nextServiceKm;
  final String photoUrl;
  final String purchaseDate;
  final bool isPrimary;
  final String notes;

  const Bike({
    required this.id,
    required this.name,
    required this.model,
    required this.type,
    required this.mileageKm,
    required this.nextServiceKm,
    this.photoUrl = 'https://images.unsplash.com/photo-1485965120184-e220f721d03e?w=600',
    this.purchaseDate = '15.05.2024',
    this.isPrimary = false,
    this.notes = '',
  });

  /// Форматований залишок до наступного техобслуговування.
  double get kmUntilService => (nextServiceKm - mileageKm).clamp(0, double.infinity);

  /// Чи потребує велосипед термінового сервісу.
  bool get needsServiceSoon => kmUntilService <= 100;

  /// Серіалізація у Map для збереження в Cloud Firestore.
  Map<String, dynamic> toMap() => {
        'name': name,
        'model': model,
        'type': type,
        'mileageKm': mileageKm,
        'nextServiceKm': nextServiceKm,
        'photoUrl': photoUrl,
        'purchaseDate': purchaseDate,
        'isPrimary': isPrimary,
        'notes': notes,
      };

  /// Створення моделі з документа Firestore.
  factory Bike.fromMap(String id, Map<String, dynamic> map) {
    return Bike(
      id: id,
      name: (map['name'] ?? '') as String,
      model: (map['model'] ?? '') as String,
      type: (map['type'] ?? '') as String,
      mileageKm: ((map['mileageKm'] ?? 0) as num).toDouble(),
      nextServiceKm: ((map['nextServiceKm'] ?? 0) as num).toDouble(),
      photoUrl: (map['photoUrl'] ?? '') as String,
      purchaseDate: (map['purchaseDate'] ?? '') as String,
      isPrimary: (map['isPrimary'] ?? false) as bool,
      notes: (map['notes'] ?? '') as String,
    );
  }

  Bike copyWith({
    String? id,
    String? name,
    String? model,
    String? type,
    double? mileageKm,
    double? nextServiceKm,
    String? photoUrl,
    String? purchaseDate,
    bool? isPrimary,
    String? notes,
  }) {
    return Bike(
      id: id ?? this.id,
      name: name ?? this.name,
      model: model ?? this.model,
      type: type ?? this.type,
      mileageKm: mileageKm ?? this.mileageKm,
      nextServiceKm: nextServiceKm ?? this.nextServiceKm,
      photoUrl: photoUrl ?? this.photoUrl,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      isPrimary: isPrimary ?? this.isPrimary,
      notes: notes ?? this.notes,
    );
  }
}

