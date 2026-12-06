import 'package:material_ui/material_ui.dart';

import 'screens/home_page.dart';
import 'screens/brand_page.dart';
import 'screens/listing_page.dart';
import 'screens/discovery_page.dart';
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
        adminStats: (_) => const AdminStats(),
      };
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

  /// Dev launcher: list of all discovery pages. Placeholder, remove after adding actual buttons
  void _openDiscoveryMenu() {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.storefront),
              title: const Text('Katalog (Kategori → Brand → Item)'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.pushNamed(context, DiscoveryRoutes.catalog);
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite_border),
              title: const Text('Wishlist'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.pushNamed(context, DiscoveryRoutes.wishlist);
              },
            ),
            ListTile(
              leading: const Icon(Icons.bookmark_border),
              title: const Text('Pencarian tersimpan'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.pushNamed(context, DiscoveryRoutes.savedSearches);
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Riwayat pencarian'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.pushNamed(context, DiscoveryRoutes.history);
              },
            ),
            ListTile(
              leading: const Icon(Icons.insights),
              title: const Text('Statistik admin'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.pushNamed(context, DiscoveryRoutes.adminStats);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      floatingActionButton: _index == 3
          ? FloatingActionButton(
              onPressed: _openDiscoveryMenu,
              tooltip: 'Halaman discovery',
              child: const Icon(Icons.menu_open),
            )
          : null,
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
