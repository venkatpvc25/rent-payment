import 'package:equatable/equatable.dart';
import 'package:rental_payment/data/models/models.dart';

abstract class TenantState extends Equatable {
  @override
  List<Object?> get props => [];
}

class TenantInitial extends TenantState {}

class TenantLoading extends TenantState {}

class TenantLoaded extends TenantState {
  final List<Tenant> tenants;
  TenantLoaded(this.tenants);

  @override
  List<Object?> get props => [tenants];
}

class TenantError extends TenantState {
  final String message;
  TenantError(this.message);

  @override
  List<Object?> get props => [message];
}
