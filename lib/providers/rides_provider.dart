import '../data/models/ride.dart';
import '../data/repositories/rides_repository.dart';
import 'cloud_list_provider.dart';

enum RideFilter { all, favorites, week, month }
enum RideSort { dateDesc, distanceDesc, titleAsc }

/// Провайдер стану списку поїздок (Provider pattern).
/// Дані синхронізуються з Cloud Firestore через [RidesRepository]:
/// - завантаження списку в реальному часі;
/// - створення / редагування / видалення (з оптимістичним оновленням);
/// - фільтрація та сортування.
class RidesProvider extends CloudListProvider<Ride> {
  RidesProvider({RidesRepository? repository})
      : super(repository ?? FirestoreRidesRepository());

  RideFilter _currentFilter = RideFilter.all;
  RideSort _currentSort = RideSort.dateDesc;
  String _searchQuery = '';

  @override
  String idOf(Ride item) => item.id;

  RideFilter get currentFilter => _currentFilter;
  RideSort get currentSort => _currentSort;
  String get searchQuery => _searchQuery;

  /// Усі поїздки без фільтрації.
  List<Ride> get allRides => List.unmodifiable(store);

  /// Відфільтровані та відсортовані поїздки для відображення у списку.
  List<Ride> get items {
    List<Ride> result = List.from(store);

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where((r) =>
              r.title.toLowerCase().contains(q) ||
              r.subtitle.toLowerCase().contains(q) ||
              r.bike.toLowerCase().contains(q))
          .toList();
    }

    switch (_currentFilter) {
      case RideFilter.favorites:
        result = result.where((r) => r.isFavorite).toList();
        break;
      case RideFilter.week:
        result = result.take(3).toList();
        break;
      case RideFilter.month:
      case RideFilter.all:
        break;
    }

    switch (_currentSort) {
      case RideSort.distanceDesc:
        result.sort((a, b) => b.distanceKm.compareTo(a.distanceKm));
        break;
      case RideSort.titleAsc:
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
      case RideSort.dateDesc:
        // Порядок за датою створення (від найновіших) задає репозиторій.
        break;
    }

    return List.unmodifiable(result);
  }

  /// Загальна дистанція всіх поїздок у км.
  double get totalDistanceKm =>
      store.fold<double>(0.0, (sum, ride) => sum + ride.distanceKm);

  /// Загальна кількість поїздок.
  int get totalCount => store.length;

  /// Пошук поїздки за її ідентифікатором.
  Ride? findById(String id) {
    try {
      return store.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  void setFilter(RideFilter filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  void setSort(RideSort sort) {
    _currentSort = sort;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // ── CRUD ──────────────────────────────────────────────────────────────

  Future<bool> addRide(Ride ride) => createItem(ride);

  Future<bool> updateRide(Ride ride) => updateItem(ride);

  Future<bool> deleteRide(String id) => deleteItem(id);

  /// Перемикання статусу «Улюблене».
  Future<bool> toggleFavorite(String id) {
    final current = findById(id);
    if (current == null) return Future.value(false);
    return updateItem(current.copyWith(isFavorite: !current.isFavorite));
  }
}
