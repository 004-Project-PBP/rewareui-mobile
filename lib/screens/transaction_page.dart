import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/listing.dart';
import '../models/titik_cod.dart';
import '../models/transaksi_cod.dart';
import '../models/ulasan.dart';
import '../services/auth_service.dart';
import '../services/listing_service.dart';
import '../services/transaksi_service.dart';

class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key, required this.auth});
  final AuthService auth;

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  static const Color bgCream = Color(0xFFF7F8F3);
  static const Color darkCharcoal = Color(0xFF1E1E1E);
  static const Color borderGray = Color(0xFFDADCD6);
  static const Color oliveBg = Color(0xFFDDE7D3);
  static const Color oliveText = Color(0xFF2F4F2F);

  late final _service = TransaksiService(widget.auth);
  int? _loadedUserId;

  late Future<List<TransaksiCod>> _transaksiFuture;
  late Future<List<TitikCod>> _titikCodFuture;
  late Future<List<Listing>> _listingsFuture;
  late Future<
      ({
        List<TransaksiCod> transaksi,
        Map<int, Listing> listingsById,
        Map<String, TitikCod> titikById,
      })> _riwayatFuture;

  int? get _currentUserId => widget.auth.profile?.idUser;
  String get _currentUserEmail => widget.auth.profile?.email ?? '';
  bool get _isAdmin => widget.auth.profile?.isAdmin ?? false;
  bool get _isLoggedIn => widget.auth.loggedIn && _currentUserId != null;

  @override
  void initState() {
    super.initState();
    _loadData();
    widget.auth.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    widget.auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  // Transactions belong to the logged-in user, so reload when that changes.
  void _onAuthChanged() {
    if (_currentUserId != _loadedUserId) _refreshData();
  }

  void _loadData() {
    _loadedUserId = _currentUserId;
    _transaksiFuture = _service.fetchTransaksi();
    _titikCodFuture = _service.fetchTitikCod();
    _listingsFuture =
        ListingService.fetchListings().catchError((_) => <Listing>[]);
    _riwayatFuture = _loadRiwayat();
    // Errors are shown by the FutureBuilder; don't also report them as
    // unhandled when the Riwayat tab isn't on screen (e.g. logged out).
    _riwayatFuture.ignore();
    _transaksiFuture.ignore();
  }

  Future<
      ({
        List<TransaksiCod> transaksi,
        Map<int, Listing> listingsById,
        Map<String, TitikCod> titikById,
      })> _loadRiwayat() async {
    final results = await Future.wait<dynamic>([
      _transaksiFuture,
      _listingsFuture,
      _titikCodFuture.catchError((_) => <TitikCod>[]),
    ]);
    final transaksi = results[0] as List<TransaksiCod>;
    final listings = results[1] as List<Listing>;
    final locations = results[2] as List<TitikCod>;
    return (
      transaksi: transaksi,
      listingsById: {for (final l in listings) l.id: l},
      titikById: {for (final t in locations) t.id: t},
    );
  }

  String _formatRupiah(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp$buf';
  }

  Future<void> _refreshData() async {
    setState(() {
      _loadData();
    });
  }

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} · $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.auth,
      builder: (context, _) {
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            backgroundColor: bgCream,
            appBar: AppBar(
              backgroundColor: bgCream,
              elevation: 0,
              title: const Text(
                'Transaksi COD',
                style: TextStyle(
                  color: darkCharcoal,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh, color: darkCharcoal),
                  onPressed: _refreshData,
                ),
              ],
              bottom: const TabBar(
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey,
                indicatorColor: darkCharcoal,
                tabs: [
                  Tab(text: 'Riwayat'),
                  Tab(text: 'Titik COD'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _buildRiwayatTab(),
                _buildTitikCodTab(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRiwayatTab() {
    if (!_isLoggedIn) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Silakan login di tab Profil untuk melihat dan mengajukan transaksi COD.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 14),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: FutureBuilder<
          ({
            List<TransaksiCod> transaksi,
            Map<int, Listing> listingsById,
            Map<String, TitikCod> titikById,
          })>(
        future: _riwayatFuture,
        builder: (context, snapshot) {
          final allTx = snapshot.data?.transaksi ?? [];
          final visibleTx = _isAdmin
              ? allTx
              : allTx
                  .where((tx) =>
                      tx.buyer == _currentUserId || tx.seller == _currentUserId)
                  .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _showAjukanTransaksiDialog,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Ajukan Transaksi COD'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkCharcoal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: Center(
                    child: Text(
                      'Gagal memuat transaksi:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                )
              else if (visibleTx.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(
                    child: Text(
                      'Belum ada riwayat transaksi.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                )
              else
                ...visibleTx.map((tx) {
                  final listing = snapshot.data!.listingsById[tx.listing];
                  final titik = snapshot.data!.titikById[tx.titikCod];
                  final isParty = tx.buyer == _currentUserId ||
                      tx.seller == _currentUserId;
                  final roleLabel = tx.buyer == _currentUserId
                      ? 'Pembeli'
                      : tx.seller == _currentUserId
                          ? 'Penjual'
                          : 'Admin';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildTransactionCard(
                      title: listing?.title ?? 'Listing #${tx.listing}',
                      price:
                          listing != null ? _formatRupiah(listing.price) : null,
                      sellerName: listing != null && listing.seller.isNotEmpty
                          ? listing.seller
                          : null,
                      locationName: titik?.namaLokasi,
                      roleLabel: roleLabel,
                      photoUrl: listing?.photo,
                      status: tx.status,
                      subtitle: tx.catatanBuyer.isNotEmpty
                          ? tx.catatanBuyer
                          : 'Tanpa catatan',
                      date: _formatDateTime(tx.jadwalTemu),
                      canReview: tx.status == 'SELESAI' && isParty,
                      onDetail: () => _showDetailDialog(
                        tx,
                        listing: listing,
                        titik: titik,
                      ),
                      onReview: () => _showUlasanDialog(tx),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTitikCodTab() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: FutureBuilder<List<TitikCod>>(
        future: _titikCodFuture,
        builder: (context, snapshot) {
          final locations = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              if (_isAdmin) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _showAddTitikCodDialog,
                    icon: const Icon(Icons.add_location_alt, size: 18),
                    label: const Text('Tambah Titik COD'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkCharcoal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: Center(
                    child: Text(
                      'Gagal memuat Titik COD:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                )
              else if (locations.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(
                    child: Text(
                      'Belum ada titik COD tersedia.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                )
              else ...[
                _buildCodMap(locations),
                const SizedBox(height: 16),
                ...locations.map(
                  (titik) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      color: Colors.white,
                      elevation: 0,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(16)),
                        side: BorderSide(color: borderGray),
                      ),
                      child: ListTile(
                        leading:
                            const Icon(Icons.location_on, color: darkCharcoal),
                        title: Text(
                          titik.namaLokasi,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          titik.deskripsiDetail.isNotEmpty
                              ? titik.deskripsiDetail
                              : '${titik.latitude.toStringAsFixed(4)}, ${titik.longitude.toStringAsFixed(4)}',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildTransactionCard({
    required String title,
    String? price,
    String? sellerName,
    String? locationName,
    required String roleLabel,
    String? photoUrl,
    required String status,
    required String subtitle,
    required String date,
    required bool canReview,
    required VoidCallback onDetail,
    required VoidCallback onReview,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (photoUrl != null && photoUrl.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    photoUrl,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 52,
                      height: 52,
                      color: bgCream,
                      child: const Icon(Icons.checkroom, color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: darkCharcoal,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        roleLabel,
                        price,
                        if (sellerName != null) 'Penjual: $sellerName',
                      ].whereType<String>().join(' • '),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: oliveBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: oliveText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 14,
              color: darkCharcoal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            [
              if (locationName != null) locationName,
              'Jadwal: $date',
            ].join(' · '),
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: onDetail,
                style: OutlinedButton.styleFrom(
                  foregroundColor: darkCharcoal,
                  side: const BorderSide(color: borderGray),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Detail'),
              ),
              if (canReview) ...[
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: onReview,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkCharcoal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Beri Ulasan'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // Add Titik COD (Admin only)
  void _showAddTitikCodDialog() {
    final formKey = GlobalKey<FormState>();
    final namaController = TextEditingController();
    final deskripsiController = TextEditingController();

    LatLng pickedPoint = const LatLng(-6.3646, 106.8296);
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: bgCream,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Tambah Titik COD',
            style: TextStyle(fontWeight: FontWeight.bold, color: darkCharcoal),
          ),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: namaController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lokasi',
                        hintText: 'Contoh: Kantin Teknik UI',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: deskripsiController,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi Detail',
                        hintText: 'Contoh: Dekat pintu masuk utama',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Tap peta untuk memilih titik',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: darkCharcoal,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 190,
                        decoration: BoxDecoration(
                          border: Border.all(color: borderGray),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter: pickedPoint,
                            initialZoom: 15.0,
                            onTap: (tapPosition, point) {
                              setDialogState(() => pickedPoint = point);
                            },
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.reware.ui',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: pickedPoint,
                                  width: 40,
                                  height: 40,
                                  child: const Icon(
                                    Icons.location_pin,
                                    color: Colors.redAccent,
                                    size: 38,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Lat: ${pickedPoint.latitude.toStringAsFixed(6)}, '
                      'Lng: ${pickedPoint.longitude.toStringAsFixed(6)}',
                      style:
                          const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting ? null : () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: darkCharcoal)),
            ),
            ElevatedButton(
              onPressed: isSubmitting
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isSubmitting = true);

                      try {
                        final newTitik = TitikCod(
                          id: '',
                          namaLokasi: namaController.text.trim(),
                          deskripsiDetail: deskripsiController.text.trim(),
                          latitude: double.parse(pickedPoint.latitude.toStringAsFixed(6)),
                          longitude: double.parse(pickedPoint.longitude.toStringAsFixed(6)),
                          isActive: true,
                        );
                        final ok =
                            await _service.createTitikCod(newTitik);
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        if (ok) {
                          _refreshData();
                        }
                      } catch (e) {
                        setDialogState(() => isSubmitting = false);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: darkCharcoal,
                foregroundColor: Colors.white,
              ),
              child: isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  // Ajukan transaksi
  void _showAjukanTransaksiDialog() async {
    final buyerId = _currentUserId;
    if (buyerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan login terlebih dahulu.')),
      );
      return;
    }

    late final List<TitikCod> locations;
    late final List<Listing> allListings;
    try {
      locations = await _titikCodFuture;
      allListings = await _listingsFuture;
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Server belum aktif: $e')),
      );
      return;
    }
    if (!mounted) return;

    if (locations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada Titik COD tersedia.')),
      );
      return;
    }

    final availableListings = allListings
        .where((l) =>
            !l.isSold &&
            l.status != 'sold' &&
            l.seller.toLowerCase() != _currentUserEmail.toLowerCase())
        .toList();

    final formKey = GlobalKey<FormState>();
    final listingController = TextEditingController();
    final catatanController = TextEditingController();
    int? selectedListingId =
        availableListings.isNotEmpty ? availableListings.first.id : null;
    String selectedTitikId = locations.first.id;
    DateTime selectedDateTime = DateTime.now().add(const Duration(days: 1));
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: bgCream,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Ajukan Transaksi COD',
            style: TextStyle(fontWeight: FontWeight.bold, color: darkCharcoal),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (availableListings.isNotEmpty)
                    DropdownButtonFormField<int>(
                      value: selectedListingId,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Listing'),
                      items: availableListings
                          .map((l) => DropdownMenuItem(
                                value: l.id,
                                child: Text(
                                  '${l.title} (${_formatRupiah(l.price)})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedListingId = val);
                        }
                      },
                    )
                  else
                    TextFormField(
                      controller: listingController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'ID Listing',
                        hintText: 'e.g. 1',
                      ),
                      validator: (v) => int.tryParse(v ?? '') == null
                          ? 'Masukkan angka valid'
                          : null,
                    ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedTitikId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Titik COD'),
                    items: locations
                        .map((t) => DropdownMenuItem(
                              value: t.id,
                              child: Text(t.namaLokasi),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedTitikId = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Jadwal Temu',
                        style: TextStyle(fontSize: 13)),
                    subtitle: Text(_formatDateTime(selectedDateTime)),
                    trailing: const Icon(Icons.calendar_today, size: 18),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDateTime,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 60)),
                      );
                      if (date == null || !context.mounted) return;
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                      );
                      if (time == null) return;
                      setDialogState(() {
                        selectedDateTime = DateTime(
                          date.year,
                          date.month,
                          date.day,
                          time.hour,
                          time.minute,
                        );
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: catatanController,
                    decoration: const InputDecoration(
                      labelText: 'Catatan Buyer',
                      hintText: 'Kontak darurat / patokan baju',
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting ? null : () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: darkCharcoal)),
            ),
            ElevatedButton(
              onPressed: isSubmitting
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isSubmitting = true);

                      final listingId = selectedListingId ??
                          int.parse(listingController.text.trim());

                      final newTx = TransaksiCod(
                        id: '',
                        listing: listingId,
                        buyer: buyerId,
                        seller: 0, // Auto-populated by Django from listing.seller
                        titikCod: selectedTitikId,
                        jadwalTemu: selectedDateTime,
                        catatanBuyer: catatanController.text.trim(),
                        status: 'DIAJUKAN',
                        alasanBatal: '',
                        createdAt: DateTime.now(),
                        updatedAt: DateTime.now(),
                      );

                      try {
                        final ok =
                            await _service.createTransaksi(newTx);
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        if (ok) {
                          _refreshData();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Transaksi COD diajukan')),
                          );
                        }
                      } catch (e) {
                        setDialogState(() => isSubmitting = false);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: darkCharcoal,
                foregroundColor: Colors.white,
              ),
              child: isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Ajukan'),
            ),
          ],
        ),
      ),
    );
  }

  // COD MAP
  Widget _buildCodMap(List<TitikCod> locations) {
    final center = locations.isNotEmpty
        ? LatLng(locations.first.latitude, locations.first.longitude)
        : const LatLng(-6.3646, 106.8296);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 240,
        decoration: BoxDecoration(
          border: Border.all(color: borderGray),
          borderRadius: BorderRadius.circular(16),
        ),
        child: FlutterMap(
          options: MapOptions(
            initialCenter: center,
            initialZoom: 15.0,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.reware.ui',
            ),
            MarkerLayer(
              markers: locations.map((titik) {
                return Marker(
                  point: LatLng(titik.latitude, titik.longitude),
                  width: 40,
                  height: 40,
                  child: GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${titik.namaLokasi} — ${titik.deskripsiDetail}',
                          ),
                        ),
                      );
                    },
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.redAccent,
                      size: 38,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleStatusUpdate(
    BuildContext dialogContext,
    String transaksiId,
    String newStatus, {
    String? alasanBatal,
  }) async {
    try {
      final ok = await _service.updateStatus(
        transaksiId,
        newStatus,
        alasanBatal: alasanBatal,
      );
      if (!dialogContext.mounted) return;
      Navigator.pop(dialogContext);
      if (ok) _refreshData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui status: $e')),
      );
    }
  }

  void _showDetailDialog(
    TransaksiCod tx, {
    Listing? listing,
    TitikCod? titik,
  }) {
    final isBuyer = _currentUserId != null && tx.buyer == _currentUserId;
    final isSeller = _currentUserId != null && tx.seller == _currentUserId;
    final canApprove = isSeller || _isAdmin;
    final canCompleteOrCancel = isBuyer || isSeller || _isAdmin;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: bgCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          listing?.title ?? 'Detail Transaksi #${tx.listing}',
          style: const TextStyle(
              fontWeight: FontWeight.bold, color: darkCharcoal),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (listing != null) ...[
                _detailRow('Harga', _formatRupiah(listing.price)),
                if (listing.seller.isNotEmpty)
                  _detailRow('Penjual', listing.seller),
              ],
              if (titik != null) _detailRow('Titik COD', titik.namaLokasi),
              _detailRow('Status', tx.status),
              _detailRow('Jadwal Temu', _formatDateTime(tx.jadwalTemu)),
              _detailRow(
                'Catatan Buyer',
                tx.catatanBuyer.isNotEmpty ? tx.catatanBuyer : '-',
              ),
              if (tx.alasanBatal.isNotEmpty)
                _detailRow('Alasan Batal', tx.alasanBatal),
              _detailRow('Dibuat', _formatDateTime(tx.createdAt)),
              const Divider(height: 20),
              const Text(
                'Ulasan',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: darkCharcoal,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 360,
                height: 180,
                child: _buildUlasanSection(tx: tx),
              ),
            ],
          ),
        ),
        actions: [
          if (tx.status == 'DIAJUKAN' && canApprove)
            TextButton(
              onPressed: () =>
                  _handleStatusUpdate(dialogContext, tx.id, 'DISETUJUI'),
              child:
                  const Text('Terima', style: TextStyle(color: Colors.green)),
            ),
          if (tx.status == 'DISETUJUI' && canCompleteOrCancel)
            TextButton(
              onPressed: () =>
                  _handleStatusUpdate(dialogContext, tx.id, 'SELESAI'),
              child: const Text('Selesaikan',
                  style: TextStyle(color: Colors.blue)),
            ),
          if ((tx.status == 'DIAJUKAN' || tx.status == 'DISETUJUI') &&
              canCompleteOrCancel)
            TextButton(
              onPressed: () => _handleStatusUpdate(
                dialogContext,
                tx.id,
                'DIBATALKAN',
                alasanBatal: isSeller
                    ? 'Ditolak oleh penjual'
                    : 'Dibatalkan oleh pembeli',
              ),
              child: const Text('Batalkan',
                  style: TextStyle(color: Colors.redAccent)),
            ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup', style: TextStyle(color: darkCharcoal)),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: darkCharcoal,
            ),
          ),
        ],
      ),
    );
  }

  // Two-way Ulasan dialog
  void _showUlasanDialog(TransaksiCod tx) {
    final reviewerId = _currentUserId;
    if (reviewerId == null ||
        (reviewerId != tx.buyer && reviewerId != tx.seller)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hanya pembeli atau penjual yang dapat memberi ulasan.'),
        ),
      );
      return;
    }
    final revieweeId = reviewerId == tx.buyer ? tx.seller : tx.buyer;

    final formKey = GlobalKey<FormState>();
    final komentarController = TextEditingController();
    int selectedRating = 5;
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: bgCream,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            reviewerId == tx.buyer ? 'Ulas Penjual' : 'Ulas Pembeli',
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: darkCharcoal),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final star = index + 1;
                      return IconButton(
                        onPressed: () =>
                            setDialogState(() => selectedRating = star),
                        icon: Icon(
                          star <= selectedRating
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 30,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: komentarController,
                    maxLines: 3,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      labelText: 'Komentar',
                      hintText: 'Tulis pengalaman COD kamu',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting ? null : () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: darkCharcoal)),
            ),
            ElevatedButton(
              onPressed: isSubmitting
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isSubmitting = true);

                      final newUlasan = Ulasan(
                        id: '',
                        transaksi: tx.id,
                        reviewer: reviewerId,
                        reviewee: revieweeId,
                        rating: selectedRating,
                        komentar: komentarController.text.trim(),
                        createdAt: DateTime.now(),
                        updatedAt: DateTime.now(),
                      );

                      try {
                        final ok =
                            await _service.createUlasan(newUlasan);
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? 'Ulasan berhasil dikirim'
                                  : 'Gagal mengirim ulasan',
                            ),
                          ),
                        );
                      } catch (e) {
                        setDialogState(() => isSubmitting = false);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: darkCharcoal,
                foregroundColor: Colors.white,
              ),
              child: isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Kirim'),
            ),
          ],
        ),
      ),
    );
  }

  String _partyLabel(int userId, TransaksiCod tx) {
    if (userId == _currentUserId) return 'Kamu';
    if (userId == tx.buyer) return 'Pembeli';
    if (userId == tx.seller) return 'Penjual';
    return 'User #$userId';
  }

  Widget _buildUlasanSection({required TransaksiCod tx}) {
    return FutureBuilder<List<Ulasan>>(
      future: _service.fetchUlasan(transaksiId: tx.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Gagal memuat ulasan.',
              style: TextStyle(color: Colors.redAccent),
            ),
          );
        }
        final allReviews = snapshot.data ?? [];
        final reviews = allReviews
            .where((r) => r.transaksi.toString() == tx.id.toString())
            .toList();
        if (reviews.isEmpty) {
          return const Center(
            child: Text(
              'Belum ada ulasan.',
              style: TextStyle(color: Colors.black54),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 4),
          itemCount: reviews.length,
          itemBuilder: (context, index) => _buildUlasanCard(reviews[index], tx),
        );
      },
    );
  }

  Widget _buildUlasanCard(Ulasan r, TransaksiCod tx) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderGray),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '★ ${r.rating}/5',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkCharcoal,
                  ),
                ),
                Text(
                  '${_partyLabel(r.reviewer, tx)} → ${_partyLabel(r.reviewee, tx)}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              r.komentar,
              style: const TextStyle(fontSize: 14, color: darkCharcoal),
            ),
          ],
        ),
      ),
    );
  }
}