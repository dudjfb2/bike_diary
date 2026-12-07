/// Data model representing a bicycle ride entry.
class Ride {
  final String id;
  final String title;
  final String subtitle;
  final String date;
  final double distanceKm;
  final String duration;
  final String bike;
  final String note;
  final bool isFavorite;

  const Ride({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.distanceKm,
    required this.duration,
    required this.bike,
    this.note = '',
    this.isFavorite = false,
  });

  /// Formatted summary string (e.g. "24,6 км · 1:12 год").
  String get formattedSummary => '${distanceKm.toStringAsFixed(1).replaceAll('.', ',')} км · $duration год';

  /// Серіалізація у Map для збереження в Cloud Firestore.
  Map<String, dynamic> toMap() => {
        'title': title,
        'subtitle': subtitle,
        'date': date,
        'distanceKm': distanceKm,
        'duration': duration,
        'bike': bike,
        'note': note,
        'isFavorite': isFavorite,
      };

  /// Створення моделі з документа Firestore.
  factory Ride.fromMap(String id, Map<String, dynamic> map) {
    return Ride(
      id: id,
      title: (map['title'] ?? '') as String,
      subtitle: (map['subtitle'] ?? '') as String,
      date: (map['date'] ?? '') as String,
      distanceKm: ((map['distanceKm'] ?? 0) as num).toDouble(),
      duration: (map['duration'] ?? '0:00') as String,
      bike: (map['bike'] ?? '') as String,
      note: (map['note'] ?? '') as String,
      isFavorite: (map['isFavorite'] ?? false) as bool,
    );
  }

  Ride copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? date,
    double? distanceKm,
    String? duration,
    String? bike,
    String? note,
    bool? isFavorite,
  }) {
    return Ride(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      date: date ?? this.date,
      distanceKm: distanceKm ?? this.distanceKm,
      duration: duration ?? this.duration,
      bike: bike ?? this.bike,
      note: note ?? this.note,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

