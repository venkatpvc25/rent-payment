import 'package:equatable/equatable.dart';

abstract class PaymentDetailEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadPayments extends PaymentDetailEvent {}
