import 'package:material_ui/material_ui.dart';

import '../models/listing.dart';
import '../services/auth_service.dart';
import '../services/listing_service.dart';
import 'listing_form_page.dart';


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
  const ListingPage({super.key, required this.auth});
  final AuthService auth;

  @override
  State<ListingPage> createState() => _ListingPageState();
}

class _ListingPageState extends State<ListingPage> {
  static const _filters = <String?, String>{
    null: 'Semua',
    'available': 'Tersedia',
    'booked': 'Dibooking',
    'sold': 'Terjual',
  };
  static const _statuses = <String, String>{
    'available': 'Tersedia',
    'booked': 'Dibooking',
    'sold': 'Terjual',
    'archived': 'Diarsipkan',
  };

  late final ListingService _service = ListingService(widget.auth);
  String? _status;
  bool _mine = false;
  Set<int> _mineIds = {};
  bool _wasLoggedIn = false;
  late Future<List<Listing>> _future;

  @override
  void initState() {
    super.initState();
    _wasLoggedIn = widget.auth.loggedIn;
    _future = _load();
    widget.auth.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    widget.auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    if (!mounted || widget.auth.loggedIn == _wasLoggedIn) return;
    _wasLoggedIn = widget.auth.loggedIn;
    if (!_wasLoggedIn) _mine = false;
    _reload();
  }

  Future<List<Listing>> _load() async {
    if (widget.auth.loggedIn) {
      try {
        final mine = await _service.fetchMine();
        _mineIds = mine.map((e) => e.id).toSet();
        if (_mine) {
          return _status == null
              ? mine
              : mine.where((e) => e.status == _status).toList();
        }
      } on ApiException {
        if (_mine) rethrow;
        _mineIds = {};
      }
    } else {
      _mineIds = {};
    }
    return _service.list(status: _status);
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _refresh() async {
    _reload();
    await _future.catchError((_) => <Listing>[]);
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _openForm({Listing? existing}) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ListingFormPage(service: _service, existing: existing),
      ),
    );
    if (changed == true) {
      _toast(existing == null ? 'Listing dibuat' : 'Listing diperbarui');
      _reload();
    }
  }

  Future<void> _changeStatus(Listing item, String status) async {
    try {
      await _service.setStatus(item.id, status);
      _toast('Status diperbarui');
      _reload();
    } on ApiException catch (e) {
      _toast(e.message);
    }
  }

  Future<void> _confirmDelete(Listing item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus listing?'),
        content: Text('"${item.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _service.delete(item.id);
      _toast('Listing dihapus');
      _reload();
    } on ApiException catch (e) {
      _toast(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.auth,
      builder: (context, _) {
        final loggedIn = widget.auth.loggedIn;
        final profile = widget.auth.profile;
        final canSell =
            profile != null && (profile.role == 'seller' || profile.isAdmin);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Lapak Thrift'),
            actions: [
              if (canSell)
                IconButton(
                  tooltip: 'Tambah listing',
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => _openForm(),
                ),
            ],
          ),
          body: Column(
            children: [
              if (loggedIn)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Semua listing'),
                        selected: !_mine,
                        onSelected: (_) {
                          _mine = false;
                          _reload();
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Listing saya'),
                        selected: _mine,
                        onSelected: (_) {
                          _mine = true;
                          _reload();
                        },
                      ),
                    ],
                  ),
                ),
              SizedBox(
                height: 56,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
              Expanded(child: _buildList()),
            ],
          ),
        );
      },
    );
  }

  Widget _buildList() {
    return FutureBuilder<List<Listing>>(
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
          return Center(
            child: Text(_mine
                ? 'Kamu belum punya listing.'
                : 'Belum ada listing.'),
          );
        }
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 110),
            itemCount: items.length,
            itemBuilder: (_, i) => _ListingCard(
              item: items[i],
              onTap: () => _showDetail(items[i]),
            ),
          ),
        );
      },
    );
  }

  void _showDetail(Listing item) {
    final isOwner = _mineIds.contains(item.id);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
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
                  child: _Photo(url: item.photo),
                ),
              ),
              const SizedBox(height: 12),
              Text(item.title, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(rupiah(item.price),
                  style: Theme.of(ctx).textTheme.titleMedium),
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
              if (isOwner) ...[
                const Divider(height: 24),
                Text('Ubah status', style: Theme.of(ctx).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _statuses.entries.map((e) {
                    return ChoiceChip(
                      label: Text(e.value),
                      selected: item.status == e.key,
                      onSelected: (_) {
                        Navigator.pop(ctx);
                        _changeStatus(item, e.key);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openForm(existing: item);
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _confirmDelete(item);
                        },
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Hapus'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.item, required this.onTap});
  final Listing item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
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
}

class _Photo extends StatelessWidget {
  const _Photo({this.url});
  final String? url;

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