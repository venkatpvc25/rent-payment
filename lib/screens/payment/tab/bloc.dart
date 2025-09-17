import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rental_payment/domain/repositories/payment_repository.dart';
import 'event.dart';
import 'state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final PaymentRepository paymentRepository;

  PaymentBloc(this.paymentRepository) : super(PaymentInitial()) {
    on<LoadPayments>((event, emit) async {
      emit(PaymentLoading());
      try {
        final payments = await paymentRepository.getPayments();
        emit(PaymentLoaded(payments));
      } catch (e) {
        emit(PaymentError(e.toString()));
      }
    });
  }
}
