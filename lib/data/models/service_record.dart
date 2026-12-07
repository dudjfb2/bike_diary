/// Модель даних для запису в журналі технічного обслуговування (ТО).
class ServiceRecord {
  final String id;
  final String bikeId;
  final String bikeName;
  final String title;
  final String serviceType; // Ланцюг, Гальма, Трансмісія, Вилка/Амортизатор, Повне ТО
  final String date;
  final double costUah;
  final String description;
  final bool isCompleted;
  final String nextDueDate;

  const ServiceRecord({
    required this.id,
    required this.bikeId,
    required this.bikeName,
    required this.title,
    required this.serviceType,
    required this.date,
    required this.costUah,
    this.description = '',
    this.isCompleted = false,
    this.nextDueDate = '',
  });

  /// Серіалізація у Map для збереження в Cloud Firestore.
  Map<String, dynamic> toMap() => {
        'bikeId': bikeId,
        'bikeName': bikeName,
        'title': title,
        'serviceType': serviceType,
        'date': date,
        'costUah': costUah,
        'description': description,
        'isCompleted': isCompleted,
        'nextDueDate': nextDueDate,
      };

  /// Створення моделі з документа Firestore.
  factory ServiceRecord.fromMap(String id, Map<String, dynamic> map) {
    return ServiceRecord(
      id: id,
      bikeId: (map['bikeId'] ?? '') as String,
      bikeName: (map['bikeName'] ?? '') as String,
      title: (map['title'] ?? '') as String,
      serviceType: (map['serviceType'] ?? '') as String,
      date: (map['date'] ?? '') as String,
      costUah: ((map['costUah'] ?? 0) as num).toDouble(),
      description: (map['description'] ?? '') as String,
      isCompleted: (map['isCompleted'] ?? false) as bool,
      nextDueDate: (map['nextDueDate'] ?? '') as String,
    );
  }

  ServiceRecord copyWith({
    String? id,
    String? bikeId,
    String? bikeName,
    String? title,
    String? serviceType,
    String? date,
    double? costUah,
    String? description,
    bool? isCompleted,
    String? nextDueDate,
  }) {
    return ServiceRecord(
      id: id ?? this.id,
      bikeId: bikeId ?? this.bikeId,
      bikeName: bikeName ?? this.bikeName,
      title: title ?? this.title,
      serviceType: serviceType ?? this.serviceType,
      date: date ?? this.date,
      costUah: costUah ?? this.costUah,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      nextDueDate: nextDueDate ?? this.nextDueDate,
    );
  }
}

