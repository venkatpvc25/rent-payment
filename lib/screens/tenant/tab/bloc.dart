import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rental_payment/domain/repositories/tenant_repository.dart';
import 'event.dart';
import 'state.dart';

class TenantBloc extends Bloc<TenantEvent, TenantState> {
  final TenantRepository tenantRepository;

  TenantBloc(this.tenantRepository) : super(TenantInitial()) {
    on<LoadTenants>((event, emit) async {
      emit(TenantLoading());
      try {
        final tenants = await tenantRepository.getTenants();
        emit(TenantLoaded(tenants));
      } catch (e) {
        emit(TenantError(e.toString()));
      }
    });
  }
}
