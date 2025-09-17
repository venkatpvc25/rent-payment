import 'package:rental_payment/data/db_helper.dart';
import 'package:sqflite/sqflite.dart';
import 'package:rental_payment/data/models/models.dart';
import 'package:rental_payment/domain/repositories/payment_repository.dart'; // abstract interface

class PaymentRepositorySqlite implements PaymentRepository {
  late Database db;

  PaymentRepositorySqlite(this.db);

  @override
  Future<void> addPayment(Payment p) async {
    await db.insert('payments', p.toMap());
  }

  @override
  Future<void> deletePayment(String id) async {
    await db.delete('payments', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<Payment?> getPaymentById(String id) async {
    final rows = await db.query('payments', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Payment.fromMap(rows.first);
  }

  @override
  Future<List<Payment>> getPayments({String? tenantId}) async {
    final rows = (tenantId == null)
        ? await db.query('payments', orderBy: 'due_date')
        : await db.query(
            'payments',
            where: 'tenant_id = ?',
            whereArgs: [tenantId],
            orderBy: 'due_date',
          );
    return rows.map((r) => Payment.fromMap(r)).toList();
  }

  @override
  Future<void> markPaymentPaid(String paymentId) async {
    await db.update(
      'payments',
      {'status': 'paid', 'paid_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [paymentId],
    );
  }

  @override
  Future<void> updatePayment(Payment p) async {
    await db.update('payments', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
  }

  // @override
  // Future<void> deletePayment(String id) async {
  //
  //   await db.delete('payments', where: 'id = ?', whereArgs: [id]);
  // }

  @override
  Future<List<Payment>> getOverduePayments({DateTime? asOf}) async {
    final check = (asOf ?? DateTime.now()).toIso8601String();
    final rows = await db.query(
      'payments',
      where: "status != 'paid' AND due_date < ?",
      whereArgs: [check],
      orderBy: 'due_date',
    );
    return rows.map((r) => Payment.fromMap(r)).toList();
  }
}
