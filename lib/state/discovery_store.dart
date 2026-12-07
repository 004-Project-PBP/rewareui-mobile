import 'package:material_ui/material_ui.dart';
import '../models/listing.dart';

class DiscoveryStore extends ChangeNotifier {
  DiscoveryStore._();
  static final DiscoveryStore instance = DiscoveryStore._();

  //Saved searches
  final List<SavedSearch> savedSearches = [];

  void addSavedSearch(SavedSearch s) {
    savedSearches.insert(0, s);
    notifyListeners();
  }

  void removeSavedSearch(int id) {
    savedSearches.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  // Search history
  final List<SearchHistoryEntry> history = [];

  void addToHistory(String keyword) {
    if (keyword.trim().isEmpty) return;
    history.insert(0, SearchHistoryEntry(
      id: DateTime.now().microsecondsSinceEpoch,
      keyword: keyword.trim(),
      searchedAt: DateTime.now(),
    ));
    notifyListeners();
  }

  void removeHistory(int id) {
    history.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  void clearHistory() {
    history.clear();
    notifyListeners();
  }

  // Wishlist
  final List<WishlistEntry> wishlistEntries = [];

  bool isWishlisted(int id) => wishlistEntries.any((e) => e.item.id == id);

  void toggleWishlist(Listing item) {
    if (isWishlisted(item.id)) {
      wishlistEntries.removeWhere((e) => e.item.id == item.id);
    } else {
      wishlistEntries.add(WishlistEntry(
        item: item,
        note: '',
        addedAt: DateTime.now(),
        isSold: item.isSold,
      ));
    }
    notifyListeners();
  }
}