import 'dart:async';
import 'package:get_it/get_it.dart';
import 'package:rental_payment/data/models/models.dart';
import 'package:rental_payment/domain/repositories/payment_repository.dart';

class PaymentRepositoryApiMock implements PaymentRepository {
  final GetIt getIt = GetIt.instance;
  late PaymentRepository repo;

  PaymentRepositoryApiMock() {
    repo = getIt<PaymentRepository>();
  }

  Future<void> _delay() => Future.delayed(const Duration(milliseconds: 300));

  @override
  Future<void> addPayment(Payment p) async {
    await _delay();
    return repo.addPayment(p);
  }

  @override
  Future<void> deletePayment(String id) async {
    await _delay();
    return repo.deletePayment(id);
  }

  @override
  Future<Payment?> getPaymentById(String id) async {
    await _delay();
    return repo.getPaymentById(id);
  }

  @override
  Future<List<Payment>> getPayments({String? tenantId}) async {
    await _delay();
    return repo.getPayments(tenantId: tenantId);
  }

  @override
  Future<void> markPaymentPaid(String paymentId) async {
    await _delay();
    return repo.markPaymentPaid(paymentId);
  }

  @override
  Future<void> updatePayment(Payment p) async {
    await _delay();
    return repo.updatePayment(p);
  }

  @override
  Future<List<Payment>> getOverduePayments({DateTime? asOf}) async {
    await _delay();
    return repo.getOverduePayments(asOf: asOf);
  }
}
