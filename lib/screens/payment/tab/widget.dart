import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:rental_payment/data/payment_repository.dart';
import 'package:rental_payment/data/tenant_repository.dart';
import 'package:rental_payment/screens/payment/tab/bloc.dart';
import 'package:rental_payment/screens/payment/tab/event.dart';
import 'package:rental_payment/screens/payment/tab/state.dart';
import 'package:rental_payment/services/mock_db.dart';

class PaymentsTab extends StatelessWidget {
  const PaymentsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final GetIt getIt = GetIt.instance;
    return BlocProvider(
      create: (context) =>
          PaymentBloc(getIt<PaymentRepository>())..add(LoadPayments()),
      child: BlocBuilder<PaymentBloc, PaymentState>(
        builder: (context, state) {
          if (state is PaymentLoading) {
            return Center(child: CircularProgressIndicator());
          } else if (state is PaymentLoaded) {
            final payments = state.payments;
            return ListView.builder(
              itemCount: payments.length,
              itemBuilder: (context, idx) {
                final p = payments[idx];
                return FutureBuilder(
                  future: getIt<TenantRepository>().getTenantById(p.tenantId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final tenant = snapshot.data;
                    return Card(
                      margin: EdgeInsets.all(8),
                      child: ListTile(
                        title: Text(
                          '${tenant?.name ?? 'Unknown'} — ₹${p.amount.toStringAsFixed(0)}',
                        ),
                        subtitle: Text(
                          'Due: ${p.dueDate.toLocal().toString().split(' ')[0]}',
                        ),
                        trailing: p.paid
                            ? Icon(Icons.check_circle, color: Colors.green)
                            : ElevatedButton(
                                child: Text('Mark Paid'),
                                onPressed: () {
                                  p.paid = true;
                                  p.paidDate = DateTime.now();
                                  (context as Element)
                                      .markNeedsBuild(); // quick rebuild
                                },
                              ),
                      ),
                    );
                  },
                );
              },
            );
          } else if (state is PaymentError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return Center(child: Text('No tenants found.'));
        },
      ),
    );
  }
}
