import 'dart:convert';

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

class Tenant {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String propertyId;

  Tenant({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.propertyId,
  });

  // For SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'property_id': propertyId,
    };
  }

  factory Tenant.fromMap(Map<String, dynamic> map) {
    return Tenant(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      propertyId: map['property_id'] ?? '',
    );
  }

  // For JSON
  String toJson() => json.encode(toMap());

  factory Tenant.fromJson(String source) => Tenant.fromMap(json.decode(source));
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
