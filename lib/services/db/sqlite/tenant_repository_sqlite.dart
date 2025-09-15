import 'package:rental_payment/data/db_helper.dart';
import 'package:sqflite/sqflite.dart';
import 'package:rental_payment/models.dart';
import 'package:rental_payment/data/tenant_repository.dart';

class TenantRepositorySqlite implements TenantRepository {
  late Database db;

  TenantRepositorySqlite(this.db);

  @override
  Future<void> addTenant(Tenant t) async {
    await db.insert('tenants', t.toMap());
  }

  @override
  Future<void> deleteTenant(String id) async {
    await db.delete('tenants', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<Tenant?> getTenantById(String id) async {
    final rows = await db.query('tenants', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Tenant.fromMap(rows.first);
  }

  @override
  Future<List<Tenant>> getTenants() async {
    final rows = await db.query('tenants', orderBy: 'name');
    return rows.map((r) => Tenant.fromMap(r)).toList();
  }

  @override
  Future<void> updateTenant(Tenant t) async {
    await db.update('tenants', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }
}
