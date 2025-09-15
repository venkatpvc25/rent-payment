import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:rental_payment/data/payment_repository.dart';
import 'package:rental_payment/models.dart';
import 'package:rental_payment/screens/tenant/detail/bloc.dart';
import 'package:rental_payment/screens/tenant/detail/event.dart';
import 'package:rental_payment/screens/tenant/detail/state.dart';
import 'package:rental_payment/services/mock_db.dart';

class TenantDetailScreen extends StatelessWidget {
  final Tenant tenant;
  const TenantDetailScreen({super.key, required this.tenant});

  @override
  Widget build(BuildContext context) {
    final GetIt getIt = GetIt.instance;
    return Scaffold(
      appBar: AppBar(title: Text(tenant.name)),
      body: BlocProvider(
        create: (context) =>
            TenantDetailBloc(getIt<PaymentRepository>(), tenant)
              ..add(LoadTenantDetail()),
        child: BlocBuilder<TenantDetailBloc, TenantDetailState>(
          builder: (context, state) {
            if (state is TenantDetailLoading) {
              return Center(child: CircularProgressIndicator());
            } else if (state is TenantDetailLoaded) {
              final payments = state.payments;
              return Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Contact: ${tenant.phone} • ${tenant.email}'),
                    SizedBox(height: 12),
                    Text(
                      'Payments:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: payments.length,
                        itemBuilder: (context, idx) {
                          final p = payments[idx];
                          return Card(
                            child: ListTile(
                              title: Text('₹${p.amount.toStringAsFixed(0)}'),
                              subtitle: Text(
                                'Due: ${p.dueDate.toLocal().toString().split(' ')[0]}',
                              ),
                              trailing: p.paid
                                  ? Icon(Icons.check, color: Colors.green)
                                  : ElevatedButton(
                                      child: Text('Mark Paid'),
                                      onPressed: () {
                                        p.paid = true;
                                        p.paidDate = DateTime.now();
                                        // since this is a simple demo, use Navigator.pop to trigger rebuild when returning
                                        Navigator.of(context).pushReplacement(
                                          MaterialPageRoute(
                                            builder: (_) => TenantDetailScreen(
                                              tenant: tenant,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            } else if (state is TenantDetailError) {
              return Center(child: Text('Error: ${state.message}'));
            }
            return Center(child: Text('No tenants found.'));
          },
        ),
      ),
    );
  }
}
