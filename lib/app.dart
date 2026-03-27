import 'package:flutter/material.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/presentation/pages/bluetooth_page.dart';
// import 'package:flutter_bluetooth_app/features/invoice/presentation/pages/invoice_list_page.dart';
// import 'package:flutter_bluetooth_app/features/notification/presentation/pages/notification_page.dart';
// import 'package:flutter_bluetooth_app/features/search/presentation/pages/search_page.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = [
    BluetoothPage(),
    // SearchPage(),
    // NotificationPage(),
    // InvoiceListPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.bluetooth), label: 'Bluetooth'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notifications'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'Invoices'),
        ],
      ),
    );
  }
}