import 'package:flutter/material.dart';
import 'package:rental_payment/core/theme/theme.dart';
import 'core/di/service_locator.dart';
import 'screens/home.dart';

const DataSource appDataSource = DataSource.sqlite;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServiceLocator(dataSource: appDataSource);
  runApp(const RentalTrackerApp());
}

class RentalTrackerApp extends StatelessWidget {
  const RentalTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rental Payment Tracker',
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
