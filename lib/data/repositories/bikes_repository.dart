import '../models/bike.dart';
import 'cloud_repository.dart';

/// Контракт репозиторію велосипедів.
abstract class BikesRepository implements CloudRepository<Bike> {}

/// Репозиторій велосипедів у Cloud Firestore: `users/{uid}/bikes`.
class FirestoreBikesRepository extends FirestoreUserCollection<Bike>
    implements BikesRepository {
  FirestoreBikesRepository({super.firestore, super.auth})
      : super(
          collection: 'bikes',
          fromMap: Bike.fromMap,
          toMap: (b) => b.toMap(),
          idOf: (b) => b.id,
        );
}

/// Локальний репозиторій велосипедів (тести / офлайн-режим без Firebase).
class InMemoryBikesRepository extends InMemoryRepository<Bike>
    implements BikesRepository {
  InMemoryBikesRepository({super.initial}) : super(idOf: (b) => b.id);
}
