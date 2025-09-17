import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rental_payment/domain/repositories/payment_repository.dart';
import 'event.dart';
import 'state.dart';

class PaymentDetailBloc extends Bloc<PaymentDetailEvent, PaymentDetailState> {
  final PaymentRepository paymentRepository;

  PaymentDetailBloc(this.paymentRepository) : super(PaymentDetailInitial()) {
    on<LoadPayments>((event, emit) async {
      emit(PaymentDetailLoading());
      try {
        final payments = await paymentRepository.getPayments();
        emit(PaymentDetailLoaded(payments));
      } catch (e) {
        emit(PaymentDetailError(e.toString()));
      }
    });
  }
}
