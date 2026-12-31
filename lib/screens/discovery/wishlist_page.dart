import 'package:material_ui/material_ui.dart';
import '../../models/listing.dart';
import '../../state/discovery_store.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  final _store = DiscoveryStore.instance;

  static const _paper = Color(0xFFF8F7F4);
  static const _ink = Color(0xFF1F1F1F);
  static const _muted = Color(0xFF8D8D8D);
  static const _star = Color(0xFF574C4C);
  static const _rule = Color(0xFF141414);
  static const _rowLine = Color(0xFFE4E7EB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        title: const Text('Wishlist', style: TextStyle(color: Color(0xFFEFEEEA))),
        backgroundColor: _ink,
        foregroundColor: const Color(0xFFEFEEEA),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 32, bottom: 24),
          child: Column(
            children: [
              const Icon(Icons.star, size: 74, color: _star),
              const SizedBox(height: 4),
              const Text('My Wishlist',
                  style: TextStyle(fontSize: 46, fontWeight: FontWeight.w800,
                      letterSpacing: 0.5, color: _ink)),
              const SizedBox(height: 46),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: const Row(children: [
                  SizedBox(width: 52), SizedBox(width: 64),
                  Expanded(flex: 2, child: Text('Product name',
                      style: TextStyle(fontWeight: FontWeight.bold, color: _ink))),
                  Expanded(child: Text('Price',
                      style: TextStyle(fontWeight: FontWeight.bold, color: _ink))),
                  Expanded(child: Text('Status',
                      style: TextStyle(fontWeight: FontWeight.bold, color: _ink))),
                  SizedBox(width: 140),
                ]),
              ),
              const Divider(height: 1, thickness: 1, color: _rule),
              Expanded(
                child: AnimatedBuilder(
                  animation: _store,
                  builder: (context, _) {
                    final entries = _store.wishlistEntries;
                    if (entries.isEmpty) {
                      return const Center(
                          child: Text('Add Products Here', style: TextStyle(color: _muted)));
                    }
                    return ListView.builder(
                      itemCount: entries.length,
                      itemBuilder: (context, index) => _buildRow(entries[index]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(WishlistEntry entry) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: _rowLine))),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: _muted),
            onPressed: () => _store.toggleWishlist(entry.item),
          ),
          const SizedBox(width: 16),
          Container(
            width: 38, height: 56,
            decoration: BoxDecoration(
                color: const Color(0xFFE8EBEF), borderRadius: BorderRadius.circular(2)),
            child: entry.item.photo != null
                ? Image.network(entry.item.photo!, fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox())
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.item.title, style: const TextStyle(fontSize: 14, color: _ink)),
                if (entry.note.isNotEmpty)
                  Text(entry.note, style: const TextStyle(
                      color: _muted, fontSize: 12, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
          Expanded(
            child: entry.item.retailPrice != null
                ? Row(children: [
                    Text('Rp${entry.item.retailPrice}',
                        style: const TextStyle(color: Color(0xFF9AA0A6), fontSize: 13,
                            decoration: TextDecoration.lineThrough)),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      color: const Color(0xFFF4EF8A),
                      child: Text('Rp${entry.item.price}',
                          style: const TextStyle(fontSize: 13, color: _ink)),
                    ),
                  ])
                : Text('Rp${entry.item.price}',
                    style: const TextStyle(fontSize: 13, color: _ink)),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: entry.item.isSold ? const Color(0xFFF7E3E1) : const Color(0xFFE9F1EB),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(entry.item.isSold ? 'Sold' : 'In Stock',
                  style: TextStyle(
                      color: entry.item.isSold ? const Color(0xFFB3261E) : const Color(0xFF3F7D55),
                      fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ),
          SizedBox(
            width: 140,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Added on: ${_formatDate(entry.addedAt)}',
                    style: const TextStyle(color: _muted, fontSize: 11)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                  decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(999)),
                  child: const Text('View item',
                      style: TextStyle(color: Color(0xFFEFEEEA), fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}