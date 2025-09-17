import 'package:rental_payment/data/models/models.dart';

abstract class PaymentRepository {
  Future<List<Payment>> getPayments({String? tenantId});
  Future<Payment?> getPaymentById(String id);
  Future<void> addPayment(Payment p);
  Future<void> updatePayment(Payment p);
  Future<void> deletePayment(String id);
  Future<void> markPaymentPaid(String paymentId);
  Future<List<Payment>> getOverduePayments({DateTime? asOf});
}
