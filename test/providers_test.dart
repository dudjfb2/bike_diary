import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bike_diary/data/models/bike.dart';
import 'package:bike_diary/data/models/ride.dart';
import 'package:bike_diary/data/models/service_record.dart';
import 'package:bike_diary/data/repositories/bikes_repository.dart';
import 'package:bike_diary/data/repositories/rides_repository.dart';
import 'package:bike_diary/data/repositories/service_repository.dart';
import 'package:bike_diary/providers/bikes_provider.dart';
import 'package:bike_diary/providers/rides_provider.dart';
import 'package:bike_diary/providers/service_provider.dart';
import 'package:bike_diary/providers/settings_provider.dart';

const _seedRides = [
  Ride(id: '1', title: 'Ранкова поїздка', subtitle: 'Стрийський парк', date: '25.09.2026', distanceKm: 24.6, duration: '1:12', bike: 'Trek Marlin 7', isFavorite: true),
  Ride(id: '2', title: 'Вечірня прогулянка', subtitle: 'Центр міста', date: '23.09.2026', distanceKm: 12.3, duration: '0:41', bike: 'Trek Marlin 7'),
  Ride(id: '3', title: 'Довгий маршрут', subtitle: 'Винники', date: '20.09.2026', distanceKm: 58.0, duration: '3:05', bike: 'Trek Marlin 7', isFavorite: true),
];

const _seedBikes = [
  Bike(id: 'bike_1', name: 'Trek Marlin 7', model: '2023', type: 'Гірський (MTB)', mileageKm: 1240, nextServiceKm: 1500, isPrimary: true),
  Bike(id: 'bike_2', name: 'Specialized Diverge E5', model: '2022', type: 'Гравійний (Gravel)', mileageKm: 420, nextServiceKm: 1000),
];

const _seedRecords = [
  ServiceRecord(id: 'srv_1', bikeId: 'bike_1', bikeName: 'Trek Marlin 7', title: 'Змащування ланцюга', serviceType: 'Ланцюг', date: '24.09.2026', costUah: 80, isCompleted: true),
  ServiceRecord(id: 'srv_2', bikeId: 'bike_1', bikeName: 'Trek Marlin 7', title: 'Заміна колодок', serviceType: 'Гальма', date: '05.10.2026', costUah: 350),
];

void main() {
  group('RidesProvider tests', () {
    late RidesProvider provider;

    setUp(() async {
      provider = RidesProvider(
        repository: InMemoryRidesRepository(initial: _seedRides),
      );
      await pumpEventQueue();
    });

    test('Loads initial rides correctly', () {
      expect(provider.allRides.isNotEmpty, true);
      expect(provider.totalDistanceKm, greaterThan(0));
    });

    test('Adds a new ride', () {
      final initialCount = provider.totalCount;
      const newRide = Ride(
        id: 'test_100',
        title: 'Тестова поїздка',
        subtitle: 'Тестовий маршрут',
        date: '01.11.2026',
        distanceKm: 15.0,
        duration: '0:45',
        bike: 'Trek Marlin 7',
      );
      provider.addRide(newRide);
      expect(provider.totalCount, initialCount + 1);
      expect(provider.findById('test_100')?.title, 'Тестова поїздка');
    });

    test('Updates an existing ride', () {
      final existing = provider.allRides.first;
      final updated = existing.copyWith(title: 'Оновлена назва');
      provider.updateRide(updated);
      expect(provider.findById(existing.id)?.title, 'Оновлена назва');
    });

    test('Deletes a ride', () {
      final existingId = provider.allRides.first.id;
      final initialCount = provider.totalCount;
      provider.deleteRide(existingId);
      expect(provider.totalCount, initialCount - 1);
      expect(provider.findById(existingId), isNull);
    });

    test('Toggles favorite status', () {
      final existing = provider.allRides.first;
      final initialFavorite = existing.isFavorite;
      provider.toggleFavorite(existing.id);
      expect(provider.findById(existing.id)?.isFavorite, !initialFavorite);
    });

    test('Filters and sorts correctly', () {
      provider.setFilter(RideFilter.favorites);
      expect(provider.items.every((r) => r.isFavorite), true);

      provider.setSort(RideSort.distanceDesc);
      final items = provider.items;
      for (int i = 0; i < items.length - 1; i++) {
        expect(items[i].distanceKm >= items[i + 1].distanceKm, true);
      }
    });
  });

  group('BikesProvider tests', () {
    late BikesProvider provider;

    setUp(() async {
      provider = BikesProvider(
        repository: InMemoryBikesRepository(initial: _seedBikes),
      );
      await pumpEventQueue();
    });

    test('Initializes with primary bike', () {
      expect(provider.bikes.isNotEmpty, true);
      expect(provider.primaryBike, isNotNull);
    });

    test('Adds and sets primary bike', () {
      const newBike = Bike(
        id: 'bike_test',
        name: 'Giant Talon 1',
        model: '2024 Black',
        type: 'Гірський (MTB)',
        mileageKm: 50.0,
        nextServiceKm: 500.0,
        isPrimary: true,
      );
      provider.addBike(newBike);
      expect(provider.primaryBike?.id, 'bike_test');
      expect(provider.findById('bike_1')?.isPrimary, false);
    });

    test('Deletes a bike', () {
      final initialCount = provider.bikes.length;
      provider.deleteBike('bike_2');
      expect(provider.bikes.length, initialCount - 1);
      expect(provider.findById('bike_2'), isNull);
    });
  });

  group('ServiceProvider tests', () {
    late ServiceProvider provider;

    setUp(() async {
      provider = ServiceProvider(
        repository: InMemoryServiceRepository(initial: _seedRecords),
      );
      await pumpEventQueue();
    });

    test('Loads initial service records', () {
      expect(provider.allRecords.isNotEmpty, true);
      expect(provider.totalSpentUah, greaterThan(0));
    });

    test('Adds new service record', () {
      final initialCount = provider.allRecords.length;
      const record = ServiceRecord(
        id: 'srv_test',
        bikeId: 'bike_1',
        bikeName: 'Trek Marlin 7',
        title: 'Заміна ланцюга KMC',
        serviceType: 'Ланцюг',
        date: '02.11.2026',
        costUah: 600.0,
      );
      provider.addRecord(record);
      expect(provider.allRecords.length, initialCount + 1);
      expect(provider.findById('srv_test')?.costUah, 600.0);
    });

    test('Toggles completed status', () {
      final record = provider.allRecords.first;
      final initialStatus = record.isCompleted;
      provider.toggleCompleted(record.id);
      expect(provider.findById(record.id)?.isCompleted, !initialStatus);
    });

    test('Filters planned and completed', () {
      provider.setFilter(ServiceFilter.planned);
      expect(provider.items.every((r) => !r.isCompleted), true);

      provider.setFilter(ServiceFilter.completed);
      expect(provider.items.every((r) => r.isCompleted), true);
    });
  });

  group('SettingsProvider tests', () {
    test('Stores and updates settings', () async {
      SharedPreferences.setMockInitialValues({
        'settings_push_notifications': false,
        'settings_distance_unit': 'милі',
      });

      final settings = SettingsProvider();
      await settings.setPushNotifications(true);
      expect(settings.pushNotifications, true);

      await settings.setDistanceUnit('км');
      expect(settings.distanceUnit, 'км');
    });
  });
}

