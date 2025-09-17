import 'package:sqflite/sqflite.dart';
import 'package:rental_payment/data/models/models.dart';
import 'package:rental_payment/domain/repositories/property_repository.dart';

class PropertyRepositorySqlite implements PropertyRepository {
  late Database db;

  PropertyRepositorySqlite(this.db);

  @override
  Future<void> addProperty(Property p) async {
    await db.insert(
      'properties',
      p.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteProperty(String id) async {
    await db.delete('properties', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<Property?> getPropertyById(String id) async {
    final rows = await db.query('properties', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Property.fromMap(rows.first);
  }

  @override
  Future<List<Property>> getProperties() async {
    final rows = await db.query('properties', orderBy: 'name');
    return rows.map((r) => Property.fromMap(r)).toList();
  }

  @override
  Future<void> updateProperty(Property p) async {
    await db.update(
      'properties',
      p.toMap(),
      where: 'id = ?',
      whereArgs: [p.id],
    );
  }
}
