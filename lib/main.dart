import 'package:flutter/material.dart';

import 'screens/home_page.dart';
import 'screens/brand_page.dart';
import 'screens/listing_page.dart';
import 'screens/discovery_page.dart';
import 'screens/transaction_page.dart';

void main() {
  runApp(const RewareApp());
}

class RewareApp extends StatelessWidget {
  const RewareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reware.ui',
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;

  static const _pages = [
    HomePage(),
    BrandPage(),
    ListingPage(),
    DiscoveryPage(),
    TransactionPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
          NavigationDestination(icon: Icon(Icons.sell), label: 'Brand'),
          NavigationDestination(icon: Icon(Icons.store), label: 'Lapak'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Katalog'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Transaksi'),
        ],
      ),
    );
  }
}
