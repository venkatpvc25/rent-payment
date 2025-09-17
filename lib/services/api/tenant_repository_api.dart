import 'dart:async';
import 'package:get_it/get_it.dart';
import 'package:rental_payment/data/models/models.dart';
import 'package:rental_payment/domain/repositories/tenant_repository.dart';

class TenantRepositoryApiMock implements TenantRepository {
  final GetIt getIt = GetIt.instance;
  late TenantRepository repo;

  TenantRepositoryApiMock() {
    repo = getIt<TenantRepository>();
  }

  Future<void> _delay() => Future.delayed(const Duration(milliseconds: 250));

  @override
  Future<void> addTenant(Tenant t) async {
    await _delay();
    return repo.addTenant(t);
  }

  @override
  Future<void> deleteTenant(String id) async {
    await _delay();
    return repo.deleteTenant(id);
  }

  @override
  Future<Tenant?> getTenantById(String id) async {
    await _delay();
    return repo.getTenantById(id);
  }

  @override
  Future<List<Tenant>> getTenants() async {
    await _delay();
    return repo.getTenants();
  }

  @override
  Future<void> updateTenant(Tenant t) async {
    await _delay();
    return repo.updateTenant(t);
  }
}
