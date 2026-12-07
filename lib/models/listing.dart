int? _toInt(dynamic v) {
  if (v == null) return null;
  return num.tryParse(v.toString())?.toInt();
}

class Listing {
  final int id;
  final String seller;
  final String title;
  final String description;
  final String? photo;
  final String? brandName;
  final String? categoryName;
  final String size;
  final String conditionLabel;
  final int price;
  final int? retailPrice;
  final int? savingsPercent;
  final int stock;
  final String codPoint;
  final String status;
  final String statusLabel;

  Listing({
    required this.id,
    required this.seller,
    required this.title,
    required this.description,
    this.photo,
    this.brandName,
    this.categoryName,
    required this.size,
    required this.conditionLabel,
    required this.price,
    this.retailPrice,
    this.savingsPercent,
    required this.stock,
    required this.codPoint,
    required this.status,
    required this.statusLabel,
  });

  bool get isSold => status == 'terjual';

  factory Listing.fromJson(Map<String, dynamic> j) => Listing(
        id: _toInt(j['id']) ?? 0,
        seller: j['seller'] ?? '',
        title: j['title'] ?? j['name'] ?? '',
        description: j['description'] ?? '',
        photo: j['photo'] ?? j['image'],
        brandName: j['brand_name'] ?? j['brand'],
        categoryName: j['category_name'] ?? j['category'],
        size: j['size'] ?? '',
        conditionLabel: j['condition_label'] ?? j['condition'],
        price: _toInt(j['price']) ?? 0,
        retailPrice: _toInt(j['retail_price']),
        savingsPercent: _toInt(j['savings_percent']) ?? _toInt(j['discount']),
        stock: _toInt(j['stock']) ?? (j['status'] == 'tersedia' ? 1 : 0),
        codPoint: j['cod_point'] ?? j['cod_location'] ?? '',
        status: j['status'] ?? '',
        statusLabel: j['status_label'] ?? '',
      );
}

class Category {
  final String name;
  final String slug;
  final int count;

  Category({required this.name, required this.slug, required this.count});

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        name: j['name'] ?? '',
        slug: j['slug'] ?? '',
        count: _toInt(j['count']) ?? _toInt(j['n_items']) ?? 0,
      );
}

class Brand {
  final String name;
  final String slug;
  final String? logo;

  Brand({required this.name, required this.slug, this.logo});

  factory Brand.fromJson(Map<String, dynamic> j) => Brand(
        name: j['name'] ?? '',
        slug: j['slug'] ?? '',
        logo: j['logo'],
      );
}

class WishlistEntry {
  final Listing item;
  final String note;
  final DateTime addedAt;
  final bool isSold;

  WishlistEntry({
    required this.item,
    required this.note,
    required this.addedAt,
    required this.isSold,
  });

  factory WishlistEntry.fromJson(Map<String, dynamic> j) => WishlistEntry(
        item: Listing.fromJson(Map<String, dynamic>.from(j['item'] ?? {})),
        note: j['note'] ?? '',
        addedAt: DateTime.tryParse(j['added_at'] ?? '') ?? DateTime.now(),
        isSold: j['is_sold'] == true || (j['item']?['status'] == 'terjual'),
      );
}

class SavedSearch {
  final int id;
  final String label;
  final String keyword;
  final Map<String, dynamic> filters;
  final DateTime updatedAt;

  SavedSearch({
    required this.id,
    required this.label,
    required this.keyword,
    required this.filters,
    required this.updatedAt,
  });

  factory SavedSearch.fromJson(Map<String, dynamic> j) => SavedSearch(
        id: _toInt(j['id']) ?? 0,
        label: j['label'] ?? '',
        keyword: j['keyword'] ?? '',
        filters: Map<String, dynamic>.from(j['filters'] ?? {}),
        updatedAt: DateTime.tryParse(j['updated_at'] ?? '') ?? DateTime.now(),
      );
}

class SearchHistoryEntry {
  final int id;
  final String keyword;
  final DateTime searchedAt;

  SearchHistoryEntry({
    required this.id,
    required this.keyword,
    required this.searchedAt,
  });

  factory SearchHistoryEntry.fromJson(Map<String, dynamic> j) =>
      SearchHistoryEntry(
        id: _toInt(j['id']) ?? 0,
        keyword: j['keyword'] ?? '',
        searchedAt: DateTime.tryParse(j['searched_at'] ?? '') ?? DateTime.now(),
      );
}