import '../models.dart';

class MockDB {
  static final List<Property> properties = [
    Property(id: 'p1', name: 'Sunrise Apartments', address: '123 Palm St'),
    Property(id: 'p2', name: 'Riverside Villa', address: '56 River Rd'),
  ];

  static final List<Tenant> tenants = [
    Tenant(
      id: 't1',
      name: 'Alice Johnson',
      phone: '+91 90000 00001',
      email: 'alice@example.com',
      propertyId: 'p1',
    ),
    Tenant(
      id: 't2',
      name: 'Bob Kumar',
      phone: '+91 90000 00002',
      email: 'bob@example.com',
      propertyId: 'p2',
    ),
  ];

  static final List<Payment> payments = [
    Payment(
      id: 'pay1',
      tenantId: 't1',
      amount: 15000,
      dueDate: DateTime.now().add(Duration(days: 5)),
    ),
    Payment(
      id: 'pay2',
      tenantId: 't2',
      amount: 12000,
      dueDate: DateTime.now().subtract(Duration(days: 3)),
      paid: false,
    ),
  ];

  // simple helpers
  static List<Payment> paymentsForTenant(String tenantId) =>
      payments.where((p) => p.tenantId == tenantId).toList();
  // ...existing code...
  static Tenant? tenantById(String id) {
    try {
      return tenants.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  static Property? propertyById(String id) {
    try {
      return properties.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // ...existing code...
}
