import '../data/models/bike.dart';
import '../data/repositories/bikes_repository.dart';
import 'cloud_list_provider.dart';

/// Провайдер стану списку велосипедів користувача (Гараж).
/// Дані синхронізуються з Cloud Firestore через [BikesRepository].
class BikesProvider extends CloudListProvider<Bike> {
  BikesProvider({BikesRepository? repository})
      : super(repository ?? FirestoreBikesRepository());

  @override
  String idOf(Bike item) => item.id;

  /// Усі велосипеди в гаражі.
  List<Bike> get bikes => List.unmodifiable(store);

  /// Основний велосипед (або перший зі списку).
  Bike? get primaryBike {
    try {
      return store.firstWhere((b) => b.isPrimary);
    } catch (_) {
      return store.isNotEmpty ? store.first : null;
    }
  }

  /// Пошук велосипеда за ID.
  Bike? findById(String id) {
    try {
      return store.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── CRUD ──────────────────────────────────────────────────────────────

  /// Знімає прапорець «основний» з усіх інших велосипедів.
  void _clearPrimaryExcept(String? keepId) {
    for (final b in List<Bike>.of(store)) {
      if (b.isPrimary && b.id != keepId) {
        updateItem(b.copyWith(isPrimary: false));
      }
    }
  }

  Future<bool> addBike(Bike bike) async {
    if (bike.isPrimary) _clearPrimaryExcept(bike.id);
    return createItem(bike);
  }

  Future<bool> updateBike(Bike bike) async {
    if (bike.isPrimary) _clearPrimaryExcept(bike.id);
    return updateItem(bike);
  }

  Future<bool> deleteBike(String id) async {
    final ok = await deleteItem(id);
    if (ok && store.isNotEmpty && !store.any((b) => b.isPrimary)) {
      updateItem(store.first.copyWith(isPrimary: true));
    }
    return ok;
  }

  /// Встановлення велосипеда як основного.
  Future<void> setPrimary(String id) async {
    _clearPrimaryExcept(id);
    final bike = findById(id);
    if (bike != null && !bike.isPrimary) {
      updateItem(bike.copyWith(isPrimary: true));
    }
  }
}
