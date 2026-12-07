import 'package:material_ui/material_ui.dart';

import 'screens/home_page.dart';
import 'screens/brand_page.dart';
import 'screens/listing_page.dart';
import 'screens/transaction_page.dart';
import 'screens/discovery/catalog_page.dart';
import 'screens/discovery/wishlist_page.dart';
import 'screens/discovery/saved_searches_page.dart';
import 'screens/discovery/search_history_page.dart';
import 'screens/discovery/admin_stats.dart';

void main() {
  runApp(const RewareApp());
}

class RewareApp extends StatelessWidget {
  const RewareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reware.ui',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      home: const MainNavigation(),
      routes: DiscoveryRoutes.table,
    );
  }
}

class DiscoveryRoutes {
  static const String catalog = '/katalog';
  static const String wishlist = '/katalog/wishlist';
  static const String savedSearches = '/katalog/pencarian-tersimpan';
  static const String history = '/katalog/riwayat';
  static const String adminStats = '/katalog/admin/statistik';

  static Map<String, WidgetBuilder> get table => {
        catalog: (_) => const CatalogPage(),
        wishlist: (_) => const WishlistPage(),
        savedSearches: (_) => const SavedSearchesPage(),
        history: (_) => const SearchHistoryPage(),
        adminStats: (_) => const AdminStatsPage(),
      };
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;

  // Index 3 is the catalog directly (no wrapper, no FAB menu).
  static const _pages = [
    HomePage(),
    BrandPage(),
    ListingPage(),
    CatalogPage(),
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