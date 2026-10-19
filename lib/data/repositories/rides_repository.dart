import 'package:flutter/foundation.dart';
import '../models/ride.dart';

/// In-memory repository managing the collection (List) of bicycle rides.
/// Uses [ChangeNotifier] so UI listeners update reactively when items are added.
class RidesRepository extends ChangeNotifier {
  RidesRepository._();

  static final RidesRepository instance = RidesRepository._();

  // Primary in-memory collection of rides
  final List<Ride> _rides = [
    const Ride(
      id: '1',
      title: 'Ранкова поїздка',
      subtitle: 'Стрийський парк',
      date: '25.09.2026',
      distanceKm: 24.6,
      duration: '1:12',
      bike: 'Trek Marlin 7',
      note: 'Сухо, +14 °C',
      isFavorite: true,
    ),
    const Ride(
      id: '2',
      title: 'Вечірня прогулянка',
      subtitle: 'Центр міста',
      date: '23.09.2026',
      distanceKm: 12.3,
      duration: '0:41',
      bike: 'Trek Marlin 7',
      note: 'Легкий темп після роботи',
      isFavorite: false,
    ),
    const Ride(
      id: '3',
      title: 'Поїздка на роботу',
      subtitle: 'Шевченківський район',
      date: '22.09.2026',
      distanceKm: 8.9,
      duration: '0:28',
      bike: 'Trek Marlin 7',
      note: 'Ранковий трафік',
      isFavorite: true,
    ),
    const Ride(
      id: '4',
      title: 'Довгий маршрут',
      subtitle: 'Винники',
      date: '20.09.2026',
      distanceKm: 58.0,
      duration: '3:05',
      bike: 'Trek Marlin 7',
      note: 'Підйоми та лісові стежки',
      isFavorite: false,
    ),
  ];

  /// Unmodifiable view of the rides collection.
  List<Ride> get rides => List.unmodifiable(_rides);

  /// Total weekly or aggregate distance in km calculated from collection.
  double get totalDistanceKm =>
      _rides.fold<double>(0.0, (sum, ride) => sum + ride.distanceKm);

  /// Adds a new ride into the beginning of the collection.
  void addRide(Ride ride) {
    _rides.insert(0, ride);
    notifyListeners();
  }

  /// Toggles favorite status of a specific ride.
  void toggleFavorite(String id) {
    final index = _rides.indexWhere((r) => r.id == id);
    if (index != -1) {
      final current = _rides[index];
      _rides[index] = current.copyWith(isFavorite: !current.isFavorite);
      notifyListeners();
    }
  }

  /// Removes a ride from the collection.
  void removeRide(String id) {
    _rides.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}
