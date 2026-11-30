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

  factory Listing.fromJson(Map<String, dynamic> j) => Listing(
        id: j['id'],
        seller: j['seller'] ?? '',
        title: j['title'] ?? '',
        description: j['description'] ?? '',
        photo: j['photo'],
        brandName: j['brand_name'],
        categoryName: j['category_name'],
        size: j['size'] ?? '',
        conditionLabel: j['condition_label'] ?? '',
        price: _toInt(j['price']) ?? 0,
        retailPrice: _toInt(j['retail_price']),
        savingsPercent: _toInt(j['savings_percent']),
        stock: _toInt(j['stock']) ?? 0,
        codPoint: j['cod_point'] ?? '',
        status: j['status'] ?? '',
        statusLabel: j['status_label'] ?? '',
      );
}