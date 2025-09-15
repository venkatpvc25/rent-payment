import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rental_payment/data/payment_repository.dart';
import 'package:rental_payment/data/tenant_repository.dart';
import 'package:rental_payment/models.dart';
import 'event.dart';
import 'state.dart';

class TenantDetailBloc extends Bloc<TenantDetailEvent, TenantDetailState> {
  final PaymentRepository paymentRepository;
  final Tenant tenant;

  TenantDetailBloc(this.paymentRepository, this.tenant)
    : super(TenantDetailInitial()) {
    on<LoadTenantDetail>((event, emit) async {
      emit(TenantDetailLoading());
      try {
        final payments = await paymentRepository.getPayments(
          tenantId: tenant.id,
        );
        emit(TenantDetailLoaded(payments));
      } catch (e) {
        emit(TenantDetailError(e.toString()));
      }
    });
  }
}
