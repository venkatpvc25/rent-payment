import 'dart:async';
import 'package:get_it/get_it.dart';
import 'package:rental_payment/data/models/models.dart';
import 'package:rental_payment/domain/repositories/property_repository.dart';
import 'package:rental_payment/services/db/sqlite/property_repository_sqlite.dart';

class PropertyRepositoryApiMock implements PropertyRepository {
  final GetIt getIt = GetIt.instance;
  late PropertyRepository repo;

  PropertyRepositoryApiMock() {
    repo = getIt<PropertyRepository>();
  }

  Future<void> _delay() => Future.delayed(const Duration(milliseconds: 250));

  @override
  Future<void> addProperty(Property p) async {
    await _delay();
    return repo.addProperty(p);
  }

  @override
  Future<void> deleteProperty(String id) async {
    await _delay();
    return repo.deleteProperty(id);
  }

  @override
  Future<Property?> getPropertyById(String id) async {
    await _delay();
    return repo.getPropertyById(id);
  }

  @override
  Future<List<Property>> getProperties() async {
    await _delay();
    return repo.getProperties();
  }

  @override
  Future<void> updateProperty(Property p) async {
    await _delay();
    return repo.updateProperty(p);
  }
}
