import 'package:rental_payment/data/payment_repository.dart';
import 'package:rental_payment/data/property_repository.dart';
import 'package:rental_payment/data/tenant_repository.dart';

class AppRepository {
  final PropertyRepository properties;
  final TenantRepository tenants;
  final PaymentRepository payments;

  AppRepository({
    required this.properties,
    required this.tenants,
    required this.payments,
  });
}
