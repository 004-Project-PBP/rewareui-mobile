import 'package:material_ui/material_ui.dart';
import '../../models/listing.dart';
import '../../state/discovery_store.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key, this.categorySlug, this.brandSlug});

  final String? categorySlug;
  final String? brandSlug;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final List<Category> _categories = [
    Category(name: 'Atasan', slug: 'atasan', count: 128),
    Category(name: 'Bawahan', slug: 'bawahan', count: 94),
    Category(name: 'Outer', slug: 'outer', count: 41),
    Category(name: 'Sepatu', slug: 'sepatu', count: 57),
    Category(name: 'Aksesori', slug: 'aksesori', count: 33),
  ];

  final List<Brand> _brands = [
    Brand(name: 'Uniqlo', slug: 'uniqlo', logo: 'uniqlo.png'),
    Brand(name: 'Zara', slug: 'zara', logo: 'zara.png'),
    Brand(name: 'H&M', slug: 'hm', logo: 'hm.png'),
  ];

  final List<Listing> _items = [
    Listing(
      id: 1, seller: 'seller.demo', title: 'Kemeja linen oversize',
      description: 'Kemeja linen oversize dari Uniqlo', photo: 'KemejaLinenOversize.png',
      brandName: 'Uniqlo', categoryName: 'atasan', size: 'L', conditionLabel: 'seperti_baru',
      price: 85000, retailPrice: 283000, savingsPercent: 70, stock: 1,
      codPoint: 'Balairung', status: 'tersedia', statusLabel: 'Tersedia',
    ),
    Listing(
      id: 2, seller: 'seller.demo', title: 'Kaos boxy heavyweight',
      description: 'Kaos boxy heavyweight dari H&M', photo: 'kaosboxyheavyweight.png',
      brandName: 'H&M', categoryName: 'atasan', size: 'M', conditionLabel: 'baik',
      price: 45000, retailPrice: 118000, savingsPercent: 62, stock: 1,
      codPoint: 'Balairung', status: 'tersedia', statusLabel: 'Tersedia',
    ),
  ];

  String? _selectedCategory;
  String? _selectedBrand;
  String _searchQuery = '';
  String _selectedSize = '';
  String _selectedCondition = '';
  String _selectedCod = '';
  double _priceMin = 0;
  double _priceMax = 500000;
  String _sortOption = 'terbaru';
  Set<int> _wishlistIds = {};

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.categorySlug;
    _selectedBrand = widget.brandSlug;
    _wishlistIds = DiscoveryStore.instance.wishlistEntries
        .map((e) => e.item.id)
        .toSet();
  }

  // Top navigation row (Wishlist / Saved / History)
  Widget _topBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      color: const Color(0xFF1F1F1F),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Katalog',
            style: TextStyle(
              color: Color(0xFFEFEEEA),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            children: [
              _topLink(context, 'Wishlist', '/katalog/wishlist', Icons.favorite_border),
              _topLink(context, 'Saved', '/katalog/pencarian-tersimpan', Icons.bookmark_border),
              _topLink(context, 'History', '/katalog/riwayat', Icons.history),
            ],
          ),
        ],
      ),
    );
  }

  Widget _topLink(BuildContext context, String label, String route, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            children: [
              Icon(icon, size: 16, color: const Color(0xFFEFEEEA)),
              const SizedBox(width: 4),
              Text(label, style: const TextStyle(color: Color(0xFFEFEEEA), fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  // Filter + sort
  List<Listing> get _filteredItems {
    final items = _items.where((item) {
      if (_selectedCategory != null && item.categoryName?.toLowerCase() != _selectedCategory) {return false;}
      if (_selectedBrand != null && item.brandName?.toLowerCase() != _selectedBrand) {return false;}
      if (_searchQuery.isNotEmpty &&
          !item.title.toLowerCase().contains(_searchQuery.toLowerCase())) {return false;}
      if (_selectedSize.isNotEmpty && item.size != _selectedSize) {return false;}
      if (_selectedCondition.isNotEmpty && item.conditionLabel != _selectedCondition) {return false;}
      if (_selectedCod.isNotEmpty && item.codPoint != _selectedCod) {return false;}
      return true;
    }).toList();

    if (_sortOption == 'termurah') {
      items.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sortOption == 'hemat') {
      items.sort((a, b) => (b.savingsPercent ?? 0).compareTo(a.savingsPercent ?? 0));
    }
    return items;
  }

  void _toggleWishlist(Listing item) {
    DiscoveryStore.instance.toggleWishlist(item);
    setState(() {
      if (_wishlistIds.contains(item.id)) {
        _wishlistIds.remove(item.id);
      } else {
        _wishlistIds.add(item.id);
      }
    });
    final added = _wishlistIds.contains(item.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(added ? 'Ditambahkan ke Wishlist' : 'Dihapus dari Wishlist'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _applyFilters() {
    if (_searchQuery.trim().isNotEmpty) {
      DiscoveryStore.instance.addToHistory(_searchQuery.trim());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Riwayat diperbarui: "$_searchQuery"')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Filter diterapkan.')),
      );
    }
  }

  Future<void> _saveSearch() async {
    final controller = TextEditingController(text: _searchQuery);
    final label = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Simpan pencarian'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nama pencarian',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (!mounted) return; 
    if (label == null || label.isEmpty) return;

    DiscoveryStore.instance.addSavedSearch(SavedSearch(
      id: DateTime.now().microsecondsSinceEpoch,
      label: label,
      keyword: _searchQuery,
      filters: {
        if (_searchQuery.isNotEmpty) 'q': _searchQuery,
        if (_selectedCategory != null) 'category': _selectedCategory,
        if (_selectedBrand != null) 'brand': _selectedBrand,
        if (_selectedSize.isNotEmpty) 'size': _selectedSize,
        if (_selectedCondition.isNotEmpty) 'condition': _selectedCondition,
        if (_selectedCod.isNotEmpty) 'cod': _selectedCod,
        'sort': _sortOption,
      },
      updatedAt: DateTime.now(),
    ));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pencarian "$label" tersimpan.'),
        action: SnackBarAction(
          label: 'Lihat',
          onPressed: () => Navigator.pushNamed(context, '/katalog/pencarian-tersimpan'),
        ),
      ),
    );
  }

  // Build
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog'),
        backgroundColor: const Color(0xFF1F1F1F),
        foregroundColor: const Color(0xFFEFEEEA),
      ),
      body: Column(
        children: [
          _topBar(context),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Breadcrumb
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        TextButton(
                          onPressed: () => setState(() {
                            _selectedCategory = null;
                            _selectedBrand = null;
                          }),
                          child: const Text('Katalog'),
                        ),
                        if (_selectedCategory != null) ...[
                          const Text(' / '),
                          Text(_categories.firstWhere((c) => c.slug == _selectedCategory).name),
                        ],
                        if (_selectedBrand != null) ...[
                          const Text(' / '),
                          Text(_brands.firstWhere((b) => b.slug == _selectedBrand).name),
                        ],
                      ],
                    ),
                  ),

                  if (_selectedCategory == null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Wrap(
                        spacing: 8, runSpacing: 8,
                        children: _categories.map((cat) => ChoiceChip(
                          label: Text('${cat.name} (${cat.count})'),
                          selected: _selectedCategory == cat.slug,
                          onSelected: (_) => setState(() {
                            _selectedCategory = cat.slug;
                            _selectedBrand = null;
                          }),
                          backgroundColor: const Color(0xFFF8F7F4),
                          selectedColor: const Color(0xFF1F1F1F),
                          labelStyle: TextStyle(
                            color: _selectedCategory == cat.slug
                                ? const Color(0xFFEFEEEA) : const Color(0xFF1F1F1F),
                          ),
                        )).toList(),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Wrap(
                        spacing: 8, runSpacing: 8,
                        children: _brands.map((brand) => ChoiceChip(
                          label: Text(brand.name),
                          selected: _selectedBrand == brand.slug,
                          onSelected: (_) => setState(() => _selectedBrand = brand.slug),
                          backgroundColor: const Color(0xFFF8F7F4),
                          selectedColor: const Color(0xFF1F1F1F),
                          labelStyle: TextStyle(
                            color: _selectedBrand == brand.slug
                                ? const Color(0xFFEFEEEA) : const Color(0xFF1F1F1F),
                          ),
                        )).toList(),
                      ),
                    ),

                  const SizedBox(height: 16),

                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF818181)),
                      borderRadius: BorderRadius.circular(24),
                      color: Colors.white,
                    ),
                    child: Column(
                      children: [
                        TextField(
                          onChanged: (v) => setState(() => _searchQuery = v),
                          decoration: const InputDecoration(
                            hintText: 'Cari item / brand...',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                decoration: const InputDecoration(
                                  labelText: 'Ukuran', border: OutlineInputBorder()),
                                value: _selectedSize.isEmpty ? null : _selectedSize,
                                items: ['S', 'M', 'L', 'XL', '42', '32']
                                    .map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                                onChanged: (v) => setState(() => _selectedSize = v ?? ''),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                decoration: const InputDecoration(
                                  labelText: 'Kondisi', border: OutlineInputBorder()),
                                value: _selectedCondition.isEmpty ? null : _selectedCondition, 
                                items: ['baru', 'seperti_baru', 'baik', 'cukup']
                                    .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                                onChanged: (v) => setState(() => _selectedCondition = v ?? ''),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Text('Titik COD: '),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _selectedCod.isEmpty ? null : _selectedCod,
                                items: ['Balairung', 'Pusat Kegiatan Mahasiswa', 'Perpustakaan Pusat']
                                    .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                                onChanged: (v) => setState(() => _selectedCod = v ?? ''),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Text('Harga: '),
                            Expanded(
                              child: Slider(
                                value: _priceMin, min: 0, max: 500000, divisions: 100, 
                                label: 'Rp${_priceMin.toInt()}',
                                onChanged: (v) => setState(() => _priceMin = v),
                              ),
                            ),
                            Expanded(
                              child: Slider(
                                value: _priceMax, min: 0, max: 500000, divisions: 100, 
                                label: 'Rp${_priceMax.toInt()}',
                                onChanged: (v) => setState(() => _priceMax = v),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Text('Urutkan: '),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _sortOption, 
                                items: const [
                                  DropdownMenuItem(value: 'terbaru', child: Text('Terbaru')),
                                  DropdownMenuItem(value: 'termurah', child: Text('Termurah')),
                                  DropdownMenuItem(value: 'hemat', child: Text('Paling Hemat')),
                                ],
                                onChanged: (v) => setState(() => _sortOption = v ?? 'terbaru'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton(
                              onPressed: _applyFilters,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1F1F1F),
                                foregroundColor: const Color(0xFFEFEEEA),
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              ),
                              child: const Text('Terapkan'),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: _saveSearch,
                              child: const Text('Simpan pencarian'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('${_filteredItems.length} item ditemukan'),
                  ),
                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, childAspectRatio: 0.75,
                        crossAxisSpacing: 16, mainAxisSpacing: 16,
                      ),
                      itemCount: _filteredItems.length,
                      itemBuilder: (context, index) => _buildItemCard(_filteredItems[index]),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(Listing item) {
    final isWishlisted = _wishlistIds.contains(item.id);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE8E8E8)),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 160,
                decoration: const BoxDecoration(
                  color: Color(0xFFEFEEEA),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: item.photo != null
                    ? Image.asset('assets/img/${item.photo}', fit: BoxFit.cover)
                    : const Center(child: Icon(Icons.image, size: 48, color: Color(0xFFBBBBBB))),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('${item.brandName ?? ''} · ${item.categoryName ?? ''} · ${item.size}',
                        style: const TextStyle(color: Color(0xFF4A4A4A), fontSize: 12),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text('Rp${item.price}',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                        if (item.retailPrice != null) ...[
                          const SizedBox(width: 6),
                          Text('Rp${item.retailPrice}',
                              style: const TextStyle(
                                  color: Color(0xFFBBBBBB), fontSize: 12,
                                  decoration: TextDecoration.lineThrough)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('COD: ${item.codPoint}',
                        style: const TextStyle(color: Color(0xFF4A4A4A), fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            top: 8, left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F1E9), borderRadius: BorderRadius.circular(999)),
              child: Text('Hemat ${item.savingsPercent ?? 0}%',
                  style: const TextStyle(
                      color: Color(0xFF7D763F), fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ),
          Positioned(
            top: 8, right: 8,
            child: IconButton(
              icon: Icon(isWishlisted ? Icons.favorite : Icons.favorite_border,
                  color: isWishlisted ? const Color(0xFFB3261E) : const Color(0xFFBBBBBB)),
              onPressed: () => _toggleWishlist(item),
            ),
          ),
        ],
      ),
    );
  }
}