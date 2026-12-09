int _toInt(dynamic v) {
  if (v == null) return 0;
  return num.tryParse(v.toString())?.toInt() ?? 0;
}

class Brand {
  final int id;
  final String name;
  final String? logoUrl;
  final String brandType;
  final List<String> categories;
  final int retailPriceMin;
  final int retailPriceMax;
  final bool isVerified;
  final String? submittedBy;
  final bool isFollowed;
  final int followerCount;

  const Brand({
    required this.id,
    required this.name,
    this.logoUrl,
    required this.brandType,
    required this.categories,
    required this.retailPriceMin,
    required this.retailPriceMax,
    required this.isVerified,
    this.submittedBy,
    required this.isFollowed,
    required this.followerCount,
  });

  static const List<String> brandTypes = [
    'Fast Fashion',
    'Lokal',
    'Premium',
    'Vintage',
  ];

  factory Brand.fromJson(Map<String, dynamic> j) => Brand(
    id: _toInt(j['id']),
    name: j['name'] ?? '',
    logoUrl: (j['logo_url'] as String?)?.isNotEmpty == true
        ? j['logo_url'] as String
        : null,
    brandType: j['brand_type'] ?? 'Fast Fashion',
    categories: (j['categories'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(),
    retailPriceMin: _toInt(j['retail_price_min']),
    retailPriceMax: _toInt(j['retail_price_max']),
    isVerified: j['is_verified'] == true,
    submittedBy: j['submitted_by'] as String?,
    isFollowed: j['is_followed'] == true,
    followerCount: _toInt(j['follower_count']),
  );
}
