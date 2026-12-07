import '../models/service_record.dart';
import 'cloud_repository.dart';

/// Контракт репозиторію записів технічного обслуговування.
abstract class ServiceRepository implements CloudRepository<ServiceRecord> {}

/// Репозиторій ТО у Cloud Firestore: `users/{uid}/service_records`.
class FirestoreServiceRepository extends FirestoreUserCollection<ServiceRecord>
    implements ServiceRepository {
  FirestoreServiceRepository({super.firestore, super.auth})
      : super(
          collection: 'service_records',
          fromMap: ServiceRecord.fromMap,
          toMap: (r) => r.toMap(),
          idOf: (r) => r.id,
        );
}

/// Локальний репозиторій ТО (тести / офлайн-режим без Firebase).
class InMemoryServiceRepository extends InMemoryRepository<ServiceRecord>
    implements ServiceRepository {
  InMemoryServiceRepository({super.initial}) : super(idOf: (r) => r.id);
}
