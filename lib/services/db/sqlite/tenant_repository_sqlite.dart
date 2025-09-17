import 'package:rental_payment/data/db_helper.dart';
import 'package:sqflite/sqflite.dart';
import 'package:rental_payment/data/models/models.dart';
import 'package:rental_payment/domain/repositories/tenant_repository.dart';

class TenantRepositorySqlite implements TenantRepository {
  late Database db;

  TenantRepositorySqlite(this.db);

  @override
  Future<void> addTenant(Tenant t) async {
    await db.insert('tenants', t.toJson());
  }

  @override
  Future<void> deleteTenant(String id) async {
    await db.delete('tenants', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<Tenant?> getTenantById(String id) async {
    final rows = await db.query('tenants', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Tenant.fromJson(rows.first);
  }

  @override
  Future<List<Tenant>> getTenants() async {
    final rows = await db.rawQuery('''
    SELECT 
      tenants.id            AS tenant_id,
      users.id              AS user_id,
      users.name            AS user_name,
      users.email           AS user_email,
      users.phone           AS user_phone,
      users.password_hash   AS user_password_hash,
      users.role            AS user_role,
      users.active          AS user_active,
      users.metadata        AS user_metadata,
      users.created_at      AS user_created_at,
      users.updated_at      AS user_updated_at
    FROM tenants
    LEFT JOIN users ON tenants.user_id = users.id
    ORDER BY tenants.id
  ''');

    return rows.map((row) {
      // Build nested user map only if user exists
      Map<String, dynamic>? userMap;
      if (row['user_id'] != null) {
        userMap = {
          'id': row['user_id'],
          'name': row['user_name'],
          'email': row['user_email'],
          'phone': row['user_phone'],
          'password_hash': row['user_password_hash'],
          'role': row['user_role'],
          'active': row['user_active'],
          'metadata': row['user_metadata'],
          'created_at': row['user_created_at'],
          'updated_at': row['user_updated_at'],
        };
      }

      return Tenant(
        id: row['tenant_id'] as String?,
        phone: row['tenant_phone'] as String?,
        email: row['tenant_email'] as String?,
        propertyId: row['tenant_property_id'] as String?,
        user: userMap != null ? User.fromJson(userMap) : null,
      );
    }).toList();
  }

  @override
  Future<void> updateTenant(Tenant t) async {
    await db.update('tenants', t.toJson(), where: 'id = ?', whereArgs: [t.id]);
  }
}
