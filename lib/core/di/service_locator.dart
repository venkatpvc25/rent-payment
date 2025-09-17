// lib/di/service_locator.dart
import 'package:get_it/get_it.dart';
import 'package:rental_payment/domain/repositories/app_repository.dart';
import 'package:rental_payment/domain/repositories/property_repository.dart';
import 'package:rental_payment/domain/repositories/tenant_repository.dart';
import 'package:rental_payment/domain/repositories/payment_repository.dart';
import 'package:rental_payment/data/db_helper.dart';
import 'package:rental_payment/services/api/property_repository_api.dart';
import 'package:rental_payment/services/api/tenant_repository_api.dart';
import 'package:rental_payment/services/api/payment_repository_api.dart';
import 'package:rental_payment/services/db/sqlite/property_repository_sqlite.dart';
import 'package:rental_payment/services/db/sqlite/tenant_repository_sqlite.dart';
import 'package:rental_payment/services/db/sqlite/payment_repository_sqlite.dart';
import 'package:sqflite/sqflite.dart';

final GetIt getIt = GetIt.instance;

enum DataSource { sqlite, apiMock }

Future<void> setupServiceLocator({
  DataSource dataSource = DataSource.sqlite,
}) async {
  if (!getIt.isRegistered<DBHelper>()) {
    getIt.registerLazySingletonAsync<DBHelper>(() async => DBHelper());
    getIt.registerSingletonAsync<Database>(() async {
      final helper = await getIt.getAsync<DBHelper>();
      Database db = await helper.initDb(); // ensure DB initialized
      return db;
    });
  }

  final db = await getIt.getAsync<Database>();

  if (dataSource == DataSource.sqlite) {
    getIt.registerSingletonAsync<PropertyRepository>(() async {
      final repo = PropertyRepositorySqlite(db);
      return repo;
    }, dependsOn: [DBHelper]);
    getIt.registerSingletonAsync<TenantRepository>(() async {
      final repo = TenantRepositorySqlite(db);
      return repo;
    }, dependsOn: [DBHelper]);
    getIt.registerSingletonAsync<PaymentRepository>(() async {
      final repo = PaymentRepositorySqlite(db);
      return repo;
    }, dependsOn: [DBHelper]);

    await getIt.allReady();
    // getIt.registerLazySingleton<PropertyRepository>(
    //   () => PropertyRepositoryApiMock(),
    // );
    // getIt.registerLazySingleton<TenantRepository>(
    //   () => TenantRepositoryApiMock(),
    // );
    // getIt.registerLazySingleton<PaymentRepository>(
    //   () => PaymentRepositoryApiMock(),
    // );

    // If your ApiMock must use DBHelper, register as async and depend on DBHelper:
    // getIt.registerSingletonAsync<PropertyRepository>(() async {
    //   final helper = await getIt.getAsync<DBHelper>();
    //   return PropertyRepositoryApiMock(dbHelper: helper);
    // }, dependsOn: [DBHelper]);

    // No need to call allReady here unless you registered async singletons above.
  }

  if (!getIt.isRegistered<AppRepository>()) {
    getIt.registerLazySingleton<AppRepository>(
      () => AppRepository(
        properties: getIt<PropertyRepository>(),
        tenants: getIt<TenantRepository>(),
        payments: getIt<PaymentRepository>(),
      ),
    );
  }
}
