import 'package:rental_payment/models.dart';

abstract class PropertyRepository {
  Future<List<Property>> getProperties();
  Future<Property?> getPropertyById(String id);
  Future<void> addProperty(Property p);
  Future<void> updateProperty(Property p);
  Future<void> deleteProperty(String id);
}
