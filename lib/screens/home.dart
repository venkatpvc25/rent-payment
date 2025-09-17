import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:rental_payment/screens/payment/tab/widget.dart';
import 'package:rental_payment/screens/tenant/tab/tenants_tab.dart';
import '../data/models/models.dart';
import '../services/mock_db.dart';

final getIt = GetIt.I;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    PropertiesTab(),
    TenantsTab(),
    PaymentsTab(),
    SettingsTab(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Rental Payment Tracker')),
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.apartment),
            label: 'Properties',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Tenants'),
          BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Payments'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.indigo,
        onTap: _onItemTapped,
      ),
    );
  }
}

class PropertiesTab extends StatelessWidget {
  const PropertiesTab({super.key});
  @override
  Widget build(BuildContext context) {
    final props = MockDB.properties;
    return ListView.builder(
      itemCount: props.length,
      itemBuilder: (context, idx) {
        final p = props[idx];
        return Card(
          margin: EdgeInsets.all(8),
          child: ListTile(
            title: Text(p.name),
            subtitle: Text(p.address),
            trailing: Icon(Icons.chevron_right),
          ),
        );
      },
    );
  }
}

class SettingsTab extends StatelessWidget {
  const SettingsTab();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Settings and integrations\n- Add authentication\n- Enable notifications\n- Integrate payments (Razorpay / Stripe)',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
