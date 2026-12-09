import 'package:material_ui/material_ui.dart';
import '../models/listing.dart';
import '../services/listing_service.dart';


String rupiah(int n) {
  final s = n.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp$buf';
}

class ListingPage extends StatefulWidget {
  const ListingPage({super.key});

  @override
  State<ListingPage> createState() => _ListingPageState();
}

class _ListingPageState extends State<ListingPage> {
  static const _filters = {
    null: 'Semua',
    'available': 'Tersedia',
    'booked': 'Dibooking',
    'sold': 'Terjual',
  };

  String? _status;
  late Future<List<Listing>> _future;

  @override
  void initState() {
    super.initState();
    _future = ListingService.fetchListings();
  }

  void _reload() {
    setState(() {
      _future = ListingService.fetchListings(status: _status);
    });
  }

  Future<void> _refresh() async {
    _reload();
    await _future.catchError((_) => <Listing>[]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lapak Thrift')),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: _filters.entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(e.value),
                    selected: _status == e.key,
                    onSelected: (_) {
                      _status = e.key;
                      _reload();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Listing>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${snap.error}', textAlign: TextAlign.center),
                        const SizedBox(height: 8),
                        FilledButton(
                            onPressed: _reload, child: const Text('Coba lagi')),
                      ],
                    ),
                  );
                }
                final items = snap.data!;
                if (items.isEmpty) {
                  return const Center(child: Text('Belum ada listing.'));
                }
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: items.length,
                    itemBuilder: (_, i) => _ListingCard(item: items[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  final Listing item;
  const _ListingCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showDetail(context),
        child: Row(
          children: [
            SizedBox(width: 110, height: 110, child: _Photo(url: item.photo)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      [item.brandName, 'Size ${item.size}', item.conditionLabel]
                          .where((e) => e != null && e.isNotEmpty)
                          .join(' • '),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(rupiah(item.price),
                        style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold)),
                    if (item.savingsPercent != null && item.savingsPercent! > 0)
                      Text('Hemat ${item.savingsPercent}% dari harga ritel',
                          style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                    height: 220,
                    width: double.infinity,
                    child: _Photo(url: item.photo)),
              ),
              const SizedBox(height: 12),
              Text(item.title,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(rupiah(item.price),
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Text(item.description),
              const Divider(height: 24),
              Text('Brand: ${item.brandName ?? '-'}'),
              Text('Kategori: ${item.categoryName ?? '-'}'),
              Text('Ukuran: ${item.size}'),
              Text('Kondisi: ${item.conditionLabel}'),
              Text('Stok: ${item.stock}'),
              Text('Titik COD: ${item.codPoint}'),
              Text('Status: ${item.statusLabel}'),
              Text('Penjual: ${item.seller}'),
            ],
          ),
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  final String? url;
  const _Photo({this.url});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: Colors.grey.shade200,
      child: const Icon(Icons.checkroom, size: 40, color: Colors.grey),
    );
    if (url == null || url!.isEmpty) return placeholder;
    return Image.network(url!,
        fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder);
  }
}