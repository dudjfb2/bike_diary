import '../data/models/service_record.dart';
import '../data/repositories/service_repository.dart';
import 'cloud_list_provider.dart';

enum ServiceFilter { all, planned, completed }

/// Провайдер стану журналу технічного обслуговування (ТО) велосипедів.
/// Дані синхронізуються з Cloud Firestore через [ServiceRepository].
class ServiceProvider extends CloudListProvider<ServiceRecord> {
  ServiceProvider({ServiceRepository? repository})
      : super(repository ?? FirestoreServiceRepository());

  ServiceFilter _currentFilter = ServiceFilter.all;

  @override
  String idOf(ServiceRecord item) => item.id;

  ServiceFilter get currentFilter => _currentFilter;

  /// Усі записи журналу.
  List<ServiceRecord> get allRecords => List.unmodifiable(store);

  /// Відфільтровані записи.
  List<ServiceRecord> get items {
    switch (_currentFilter) {
      case ServiceFilter.planned:
        return store.where((r) => !r.isCompleted).toList();
      case ServiceFilter.completed:
        return store.where((r) => r.isCompleted).toList();
      case ServiceFilter.all:
        return List.unmodifiable(store);
    }
  }

  /// Загальна сума витрат на фактично виконане обслуговування.
  double get totalSpentUah => store
      .where((r) => r.isCompleted)
      .fold<double>(0.0, (sum, item) => sum + item.costUah);

  /// Сума запланованих робіт (ще не виконаних).
  double get totalPlannedUah => store
      .where((r) => !r.isCompleted)
      .fold<double>(0.0, (sum, item) => sum + item.costUah);

  /// Кількість запланованих (активних) робіт.
  int get pendingCount => store.where((r) => !r.isCompleted).length;

  /// Пошук запису за ID.
  ServiceRecord? findById(String id) {
    try {
      return store.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  void setFilter(ServiceFilter filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  // ── CRUD ──────────────────────────────────────────────────────────────

  Future<bool> addRecord(ServiceRecord record) => createItem(record);

  Future<bool> updateRecord(ServiceRecord record) => updateItem(record);

  Future<bool> deleteRecord(String id) => deleteItem(id);

  /// Перемикання статусу завершення.
  Future<bool> toggleCompleted(String id) {
    final current = findById(id);
    if (current == null) return Future.value(false);
    return updateItem(current.copyWith(isCompleted: !current.isCompleted));
  }
}
