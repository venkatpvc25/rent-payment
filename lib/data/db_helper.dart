import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  static const _dbName = 'rental_tracker.db';
  static const _dbVersion = 1;

  Future<Database> initDb() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _dbName);
    final db = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );

    // Ensure foreign keys are enforced
    await db.execute('PRAGMA foreign_keys = ON;');
    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    // USERS
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE,
        phone TEXT,
        password_hash TEXT,
        role TEXT DEFAULT 'landlord',
        active INTEGER DEFAULT 1,
        metadata TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT DEFAULT (datetime('now'))
      )
    ''');

    // PROPERTIES
    await db.execute('''
      CREATE TABLE properties (
        id TEXT PRIMARY KEY,
        owner_id TEXT NOT NULL,
        title TEXT NOT NULL,
        address TEXT,
        city TEXT,
        state TEXT,
        postal_code TEXT,
        country TEXT DEFAULT 'IN',
        latitude REAL,
        longitude REAL,
        notes TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY(owner_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // UNITS
    await db.execute('''
      CREATE TABLE units (
        id TEXT PRIMARY KEY,
        property_id TEXT NOT NULL,
        unit_number TEXT,
        bedrooms INTEGER,
        bathrooms INTEGER,
        area_sqft REAL,
        status TEXT DEFAULT 'vacant',
        notes TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY(property_id) REFERENCES properties(id) ON DELETE CASCADE
      )
    ''');

    // TENANTS
    await db.execute('''
      CREATE TABLE tenants (
        id TEXT PRIMARY KEY,
        user_id TEXT,
        unit_id TEXT,
        lease_start TEXT,
        lease_end TEXT,
        monthly_rent REAL,
        security_deposit REAL,
        lease_status TEXT DEFAULT 'active',
        metadata TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE SET NULL,
        FOREIGN KEY(unit_id) REFERENCES units(id) ON DELETE SET NULL
      )
    ''');

    // PAYMENTS
    await db.execute('''
      CREATE TABLE payments (
        id TEXT PRIMARY KEY,
        tenant_id TEXT NOT NULL,
        external_transaction_id TEXT,
        amount REAL NOT NULL,
        currency TEXT DEFAULT 'INR',
        late_fee REAL DEFAULT 0,
        due_date TEXT,
        paid_at TEXT,
        status TEXT DEFAULT 'pending',
        method TEXT,
        notes TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY(tenant_id) REFERENCES tenants(id) ON DELETE CASCADE
      )
    ''');

    // PAYMENT RECEIPTS
    await db.execute('''
      CREATE TABLE payment_receipts (
        id TEXT PRIMARY KEY,
        payment_id TEXT NOT NULL,
        receipt_url TEXT,
        receipt_pdf BLOB,
        issued_at TEXT DEFAULT (datetime('now')),
        created_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY(payment_id) REFERENCES payments(id) ON DELETE CASCADE
      )
    ''');

    // REMINDERS
    await db.execute('''
      CREATE TABLE reminders (
        id TEXT PRIMARY KEY,
        tenant_id TEXT,
        payment_id TEXT,
        channel TEXT NOT NULL,
        status TEXT DEFAULT 'scheduled',
        scheduled_at TEXT NOT NULL,
        sent_at TEXT,
        attempts INTEGER DEFAULT 0,
        payload TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY(tenant_id) REFERENCES tenants(id) ON DELETE CASCADE,
        FOREIGN KEY(payment_id) REFERENCES payments(id) ON DELETE CASCADE
      )
    ''');

    // MAINTENANCE REQUESTS
    await db.execute('''
      CREATE TABLE maintenance_requests (
        id TEXT PRIMARY KEY,
        tenant_id TEXT,
        unit_id TEXT,
        title TEXT,
        description TEXT,
        priority TEXT DEFAULT 'normal',
        status TEXT DEFAULT 'open',
        assignee_id TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY(tenant_id) REFERENCES tenants(id),
        FOREIGN KEY(unit_id) REFERENCES units(id),
        FOREIGN KEY(assignee_id) REFERENCES users(id)
      )
    ''');

    // EXPENSES
    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        property_id TEXT,
        title TEXT,
        description TEXT,
        amount REAL NOT NULL,
        category TEXT,
        incurred_at TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY(property_id) REFERENCES properties(id)
      )
    ''');

    // ATTACHMENTS (polymorphic)
    await db.execute('''
      CREATE TABLE attachments (
        id TEXT PRIMARY KEY,
        owner_type TEXT NOT NULL,
        owner_id TEXT NOT NULL,
        filename TEXT,
        content_type TEXT,
        size INTEGER,
        url TEXT,
        created_at TEXT DEFAULT (datetime('now'))
      )
    ''');

    // WEBHOOKS
    await db.execute('''
      CREATE TABLE webhooks (
        id TEXT PRIMARY KEY,
        payment_id TEXT,
        provider TEXT,
        event_type TEXT,
        payload TEXT,
        status TEXT DEFAULT 'received',
        attempts INTEGER DEFAULT 0,
        received_at TEXT DEFAULT (datetime('now')),
        processed_at TEXT,
        FOREIGN KEY(payment_id) REFERENCES payments(id)
      )
    ''');

    // AUDIT LOGS
    await db.execute('''
      CREATE TABLE audit_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT,
        action TEXT NOT NULL,
        resource_type TEXT,
        resource_id TEXT,
        changes TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY(user_id) REFERENCES users(id)
      )
    ''');

    // NOTIFICATIONS
    await db.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        user_id TEXT,
        channel TEXT,
        title TEXT,
        body TEXT,
        payload TEXT,
        status TEXT DEFAULT 'queued',
        created_at TEXT DEFAULT (datetime('now')),
        sent_at TEXT,
        FOREIGN KEY(user_id) REFERENCES users(id)
      )
    ''');

    // CREDIT REPORTS
    await db.execute('''
      CREATE TABLE credit_reports (
        id TEXT PRIMARY KEY,
        tenant_id TEXT,
        bureau TEXT,
        status TEXT,
        payload TEXT,
        reported_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY(tenant_id) REFERENCES tenants(id)
      )
    ''');

    // Indexes for common queries
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_properties_owner ON properties(owner_id);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_units_property ON units(property_id);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_tenants_unit ON tenants(unit_id);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_tenants_user ON tenants(user_id);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_payments_tenant ON payments(tenant_id);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_payments_status_due ON payments(status, due_date);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_reminders_schedule ON reminders(scheduled_at);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_reminders_tenant ON reminders(tenant_id);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_maintenance_unit ON maintenance_requests(unit_id);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_maintenance_status ON maintenance_requests(status);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_expenses_property ON expenses(property_id);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_attachments_owner ON attachments(owner_type, owner_id);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_webhooks_payment ON webhooks(payment_id);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_audit_user ON audit_logs(user_id);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id);",
    );
    await db.execute(
      "CREATE INDEX IF NOT EXISTS idx_credit_tenant ON credit_reports(tenant_id);",
    );

    // Seed minimal sample data: one user, two properties, two tenants, two payments
    // NOTE: use fixed ids for easy reference in sample UI
    await db.insert('users', {
      'id': 'u1',
      'name': 'Demo Landlord',
      'email': 'landlord@example.com',
      'phone': '+911234567890',
      'role': 'landlord',
    });

    await db.insert('properties', {
      'id': 'p1',
      'owner_id': 'u1',
      'title': 'Sunrise Apartments',
      'address': '123 Palm St',
    });
    await db.insert('properties', {
      'id': 'p2',
      'owner_id': 'u1',
      'title': 'Riverside Villa',
      'address': '56 River Rd',
    });

    await db.insert('units', {
      'id': 'unit1',
      'property_id': 'p1',
      'unit_number': 'A1',
      'bedrooms': 2,
    });
    await db.insert('units', {
      'id': 'unit2',
      'property_id': 'p2',
      'unit_number': 'B2',
      'bedrooms': 3,
    });

    await db.insert('tenants', {
      'id': 't1',
      'user_id': null,
      'unit_id': 'unit1',
      'lease_start': DateTime.now()
          .subtract(Duration(days: 30))
          .toIso8601String(),
      'lease_end': DateTime.now().add(Duration(days: 335)).toIso8601String(),
      'monthly_rent': 15000,
    });
    await db.insert('tenants', {
      'id': 't2',
      'user_id': null,
      'unit_id': 'unit2',
      'lease_start': DateTime.now()
          .subtract(Duration(days: 60))
          .toIso8601String(),
      'lease_end': DateTime.now().add(Duration(days: 305)).toIso8601String(),
      'monthly_rent': 12000,
    });

    await db.insert('payments', {
      'id': 'pay1',
      'tenant_id': 't1',
      'amount': 15000,
      'due_date': DateTime.now().add(Duration(days: 5)).toIso8601String(),
      'status': 'pending',
      'currency': 'INR',
    });
    await db.insert('payments', {
      'id': 'pay2',
      'tenant_id': 't2',
      'amount': 12000,
      'due_date': DateTime.now().subtract(Duration(days: 3)).toIso8601String(),
      'status': 'pending',
      'currency': 'INR',
    });
  }
}
