import '../models/ride.dart';
import 'cloud_repository.dart';

/// Контракт репозиторію поїздок.
abstract class RidesRepository implements CloudRepository<Ride> {}

/// Репозиторій поїздок у Cloud Firestore: `users/{uid}/rides`.
class FirestoreRidesRepository extends FirestoreUserCollection<Ride>
    implements RidesRepository {
  FirestoreRidesRepository({super.firestore, super.auth})
      : super(
          collection: 'rides',
          fromMap: Ride.fromMap,
          toMap: (r) => r.toMap(),
          idOf: (r) => r.id,
        );
}

/// Локальний репозиторій поїздок (тести / офлайн-режим без Firebase).
class InMemoryRidesRepository extends InMemoryRepository<Ride>
    implements RidesRepository {
  InMemoryRidesRepository({super.initial}) : super(idOf: (r) => r.id);
}
