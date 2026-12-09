import 'package:material_ui/material_ui.dart';

import 'services/auth_service.dart';
import 'theme.dart';
import 'screens/home_page.dart';
import 'screens/brand_page.dart';
import 'screens/listing_page.dart';
import 'screens/transaction_page.dart';
import 'screens/onboarding/onboarding_page.dart';
import 'widgets/floating_nav_bar.dart';
import 'screens/discovery/catalog_page.dart';
import 'screens/discovery/wishlist_page.dart';
import 'screens/discovery/saved_searches_page.dart';
import 'screens/discovery/search_history_page.dart';
import 'screens/discovery/admin_stats.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final seen = await onboardingSeen();
  runApp(RewareApp(auth: AuthService()..restore(), showOnboarding: !seen));
}

class RewareApp extends StatefulWidget {
  const RewareApp({super.key, required this.auth, this.showOnboarding = false});
  final AuthService auth;
  final bool showOnboarding;

  @override
  State<RewareApp> createState() => _RewareAppState();
}

class _RewareAppState extends State<RewareApp> {
  late bool _onboarding = widget.showOnboarding;
  int _startTab = 0;

  void _finishOnboarding(OnboardingExit exit) {
    markOnboardingSeen();
    setState(() {
      _onboarding = false;
      _startTab = exit == OnboardingExit.signIn
          ? MainNavigation.profileTab
          : MainNavigation.shopTab;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reware.ui',
      theme: buildTheme(),
      debugShowCheckedModeBanner: false,
      builder: phoneFrame,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: _onboarding
            ? OnboardingPage(onDone: _finishOnboarding)
            : MainNavigation(auth: widget.auth, initialIndex: _startTab),
      ),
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
  const MainNavigation({super.key, required this.auth, this.initialIndex = 0});
  final AuthService auth;
  final int initialIndex;

  static const profileTab = 0;
  static const shopTab = 2;

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  late int _index = widget.initialIndex;

  // Index 3 is the catalog directly (no wrapper, no FAB menu).
  late final _pages = [
    HomePage(auth: widget.auth),
    BrandPage(auth: widget.auth),
    ListingPage(auth: widget.auth),
    const CatalogPage(),
    TransactionPage(auth: widget.auth),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: FloatingNavBar(
        index: _index,
        onChanged: (i) => setState(() => _index = i),
        items: const [
          NavItem(Icons.person_outline_rounded, Icons.person_rounded, 'Profil'),
          NavItem(Icons.sell_outlined, Icons.sell_rounded, 'Brand'),
          NavItem(Icons.storefront_outlined, Icons.storefront_rounded, 'Lapak'),
          NavItem(Icons.search_rounded, Icons.manage_search_rounded, 'Katalog'),
          NavItem(
            Icons.receipt_long_outlined,
            Icons.receipt_long_rounded,
            'Transaksi',
          ),
        ],
      ),
    );
  }
}
