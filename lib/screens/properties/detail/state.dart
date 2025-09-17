import 'package:equatable/equatable.dart';
import 'package:rental_payment/data/models/models.dart';

abstract class PaymentDetailState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PaymentDetailInitial extends PaymentDetailState {}

class PaymentDetailLoading extends PaymentDetailState {}

class PaymentDetailLoaded extends PaymentDetailState {
  final List<Payment> payments;
  PaymentDetailLoaded(this.payments);

  @override
  List<Object?> get props => [payments];
}

class PaymentDetailError extends PaymentDetailState {
  final String message;
  PaymentDetailError(this.message);

  @override
  List<Object?> get props => [message];
}
