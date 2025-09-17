import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:rental_payment/domain/repositories/tenant_repository.dart';
import 'package:rental_payment/screens/tenant/tab/bloc.dart';
import 'package:rental_payment/screens/tenant/tab/event.dart';
import 'package:rental_payment/screens/tenant/tab/state.dart';
import '../detail/screen.dart';

class TenantsTab extends StatelessWidget {
  const TenantsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final GetIt getIt = GetIt.instance;
    return BlocProvider(
      create: (context) =>
          TenantBloc(getIt<TenantRepository>())..add(LoadTenants()),
      child: BlocBuilder<TenantBloc, TenantState>(
        builder: (context, state) {
          if (state is TenantLoading) {
            return Center(child: CircularProgressIndicator());
          } else if (state is TenantLoaded) {
            final tenants = state.tenants;
            return ListView.builder(
              itemCount: tenants.length,
              itemBuilder: (context, idx) {
                final t = tenants[idx];
                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(t.user?.name ?? 'n/a'),
                    subtitle: Text(t.user?.phone ?? 'n/a'),
                    trailing: Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TenantDetailScreen(tenant: t),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          } else if (state is TenantError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return Center(child: Text('No tenants found.'));
        },
      ),
    );
  }
}
