import 'package:rental_payment/domain/repositories/payment_repository.dart';
import 'package:rental_payment/domain/repositories/property_repository.dart';
import 'package:rental_payment/domain/repositories/tenant_repository.dart';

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
