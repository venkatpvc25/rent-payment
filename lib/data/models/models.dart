import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';

part 'models.g.dart';

class Property {
  final String id;
  final String name;
  final String address;

  Property({required this.id, required this.name, required this.address});

  // For SQLite
  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'address': address};
  }

  factory Property.fromMap(Map<String, dynamic> map) {
    return Property(
      id: map['id'] as String,
      name: map['name'] as String,
      address: map['address'] ?? '',
    );
  }

  // For JSON
  String toJson() => json.encode(toMap());

  factory Property.fromJson(String source) =>
      Property.fromMap(json.decode(source));
}

@JsonSerializable()
class Tenant {
  final String? id;
  final String? phone;
  final String? email;
  final String? propertyId;
  final User? user;

  Tenant({this.id, this.phone, this.email, this.propertyId, this.user});

  factory Tenant.fromJson(Map<String, dynamic> json) => _$TenantFromJson(json);
  Map<String, dynamic> toJson() => _$TenantToJson(this);
}

class Payment {
  final String id;
  final String tenantId;
  final double amount;
  final DateTime dueDate;
  bool paid;
  DateTime? paidDate;

  Payment({
    required this.id,
    required this.tenantId,
    required this.amount,
    required this.dueDate,
    this.paid = false,
    this.paidDate,
  });

  // For SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tenant_id': tenantId,
      'amount': amount,
      'due_date': dueDate.toIso8601String(),
      'paid': paid ? 1 : 0,
      'paid_date': paidDate?.toIso8601String(),
    };
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'] as String,
      tenantId: map['tenant_id'] as String,
      amount: (map['amount'] as num).toDouble(),
      dueDate: DateTime.parse(map['due_date']),
      paid: (map['paid'] ?? 0) == 1,
      paidDate: map['paid_date'] != null
          ? DateTime.tryParse(map['paid_date'])
          : null,
    );
  }

  // For JSON
  String toJson() => json.encode(toMap());

  factory Payment.fromJson(String source) =>
      Payment.fromMap(json.decode(source));
}

class User {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? passwordHash;
  final String role;
  final bool active;
  final String?
  metadata; // you can decode this as Map<String, dynamic> if needed
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.passwordHash,
    this.role = 'landlord',
    this.active = true,
    this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create a User from a Map (JSON or SQLite row)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      passwordHash: json['password_hash'] as String?,
      role: json['role'] as String? ?? 'landlord',
      active: (json['active'] is int)
          ? (json['active'] == 1)
          : (json['active'] as bool? ?? true),
      metadata: json['metadata'] as String?,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  /// Convert User to Map (for JSON or SQLite insert/update)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'password_hash': passwordHash,
      'role': role,
      'active': active ? 1 : 0, // SQLite uses INTEGER
      'metadata': metadata,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
