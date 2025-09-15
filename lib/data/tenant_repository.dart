import 'package:rental_payment/models.dart';

abstract class TenantRepository {
  Future<List<Tenant>> getTenants();
  Future<Tenant?> getTenantById(String id);
  Future<void> addTenant(Tenant t);
  Future<void> updateTenant(Tenant t);
  Future<void> deleteTenant(String id);
}
