import 'package:equatable/equatable.dart';

abstract class TenantDetailEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadTenantDetail extends TenantDetailEvent {}
