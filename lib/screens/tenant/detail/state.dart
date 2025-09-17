import 'package:equatable/equatable.dart';
import 'package:rental_payment/data/models/models.dart';

abstract class TenantDetailState extends Equatable {
  @override
  List<Object?> get props => [];
}

class TenantDetailInitial extends TenantDetailState {}

class TenantDetailLoading extends TenantDetailState {}

class TenantDetailLoaded extends TenantDetailState {
  final List<Payment> payments;
  TenantDetailLoaded(this.payments);

  @override
  List<Object?> get props => [payments];
}

class TenantDetailError extends TenantDetailState {
  final String message;
  TenantDetailError(this.message);

  @override
  List<Object?> get props => [message];
}
