import 'package:material_ui/material_ui.dart';  
import '../models/titik_cod.dart';
import '../models/transaksi_cod.dart';
import '../services/transaksi_service.dart';
import '../models/ulasan.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  static const Color bgCream = Color(0xFFF7F8F3);
  static const Color darkCharcoal = Color(0xFF1E1E1E);
  static const Color borderGray = Color(0xFFDADCD6);
  static const Color oliveBg = Color(0xFFDDE7D3);
  static const Color oliveText = Color(0xFF2F4F2F);

  late Future<List<TransaksiCod>> _transaksiFuture;
  late Future<List<TitikCod>> _titikCodFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _transaksiFuture = TransaksiService.fetchTransaksi();
    _titikCodFuture = TransaksiService.fetchTitikCod();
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
            labelColor: darkCharcoal,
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
  }

  Widget _buildRiwayatTab() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: FutureBuilder<List<TransaksiCod>>(
        future: _transaksiFuture,
        builder: (context, snapshot) {
          return ListView(
            padding: const EdgeInsets.all(16),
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
              else if (!snapshot.hasData || snapshot.data!.isEmpty)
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
                ...snapshot.data!.map(
                  (tx) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildTransactionCard(
                      title: 'Listing #${tx.listing}',
                      status: tx.status,
                      subtitle: tx.catatanBuyer.isNotEmpty
                          ? tx.catatanBuyer
                          : 'Tanpa catatan',
                      date: _formatDateTime(tx.jadwalTemu),
                      onDetail: () => _showDetailDialog(tx),
                      onReview: () => _showUlasanDialog(tx),
                    ),
                  ),
                ),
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
            padding: const EdgeInsets.all(16),
            children: [
              if (isAdmin) ...[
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
                        leading: const Icon(Icons.location_on, color: darkCharcoal),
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
    required String status,
    required String subtitle,
    required String date,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: darkCharcoal,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
            'Jadwal: $date',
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
              if (status == 'SELESAI') ...[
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


  //Add titikCOD
  bool get isAdmin => true; // TODO: replace with auth provider's isStaff/isAdmin flag

  void _showAddTitikCodDialog() {
    final formKey = GlobalKey<FormState>();
    final namaController = TextEditingController();
    final deskripsiController = TextEditingController();

    // Default to UI area (matches your Perpustakaan Pusat UI map)
    LatLng pickedPoint = const LatLng(-6.3646, 106.8296);
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: bgCream,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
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
                        // Pass pickedPoint.latitude and pickedPoint.longitude
                        // to your TitikCod model / TransaksiService create method
                        final newTitik = TitikCod(
                          id: '',
                          namaLokasi: namaController.text.trim(),
                          deskripsiDetail: deskripsiController.text.trim(),
                          latitude: pickedPoint.latitude, 
                          longitude: pickedPoint.longitude, 
                          isActive: true,
                        );
                        final ok = await TransaksiService.createTitikCod(newTitik);
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        if (ok) {
                          setState(() {}); // re-runs the FutureBuilder in _buildTitikCodTab()  <-- replace this line with _refreshData();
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
    final locations = await _titikCodFuture;
    if (!mounted) return;

    if (locations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada Titik COD tersedia.')),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final listingController = TextEditingController();
    final catatanController = TextEditingController();
    String selectedTitikId = locations.first.id;
    DateTime selectedDateTime = DateTime.now().add(const Duration(days: 1));
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: bgCream,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                  TextFormField(
                    controller: listingController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'ID Listing',
                      hintText: 'e.g. 1',
                    ),
                    validator: (v) =>
                        int.tryParse(v ?? '') == null ? 'Masukkan angka valid' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedTitikId,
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
                    title: const Text('Jadwal Temu', style: TextStyle(fontSize: 13)),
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

                      final newTx = TransaksiCod(
                        id: '',
                        listing: int.parse(listingController.text.trim()),
                        buyer: 1, // TODO: replace with logged-in user ID
                        seller: 2, // TODO: replace with listing's seller ID
                        titikCod: selectedTitikId,
                        jadwalTemu: selectedDateTime,
                        catatanBuyer: catatanController.text.trim(),
                        status: 'DIAJUKAN',
                        alasanBatal: '',
                        createdAt: DateTime.now(),
                        updatedAt: DateTime.now(),
                      );

                      try {
                        final ok = await TransaksiService.createTransaksi(newTx);
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        if (ok) {
                          _refreshData();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Transaksi COD diajukan')),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Gagal mengajukan transaksi')),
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
  //COD MAP
  Widget _buildCodMap(List<TitikCod> locations) {
    // Default center: Universitas Indonesia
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
  
  void _showDetailDialog(TransaksiCod tx) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: bgCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Detail Transaksi #${tx.listing}',
          style: const TextStyle(fontWeight: FontWeight.bold, color: darkCharcoal),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
              child: _buildUlasanSection(transaksiId: tx.id),
            ),
          ],
        ),
        actions: [
          // TODO: Restrict Terima/Selesaikan/Batalkan to buyer vs. seller once auth is ready.
          if (tx.status == 'DIAJUKAN') ...[
            TextButton(
              onPressed: () async {
                final ok = await TransaksiService.updateStatus(tx.id, 'DITERIMA');
                if (!context.mounted) return;
                Navigator.pop(context);
                if (ok) _refreshData();
              },
              child: const Text('Terima', style: TextStyle(color: Colors.green)),
            ),
          ],
          if (tx.status == 'DITERIMA') ...[
            TextButton(
              onPressed: () async {
                final ok = await TransaksiService.updateStatus(tx.id, 'SELESAI');
                if (!context.mounted) return;
                Navigator.pop(context);
                if (ok) _refreshData();
              },
              child: const Text('Selesaikan', style: TextStyle(color: Colors.blue)),
            ),
          ],
          if (tx.status == 'DIAJUKAN' || tx.status == 'DITERIMA') ...[
            TextButton(
              onPressed: () async {
                final ok = await TransaksiService.updateStatus(
                  tx.id,
                  'DIBATALKAN',
                  alasanBatal: 'Dibatalkan oleh pengguna',
                );
                if (!context.mounted) return;
                Navigator.pop(context);
                if (ok) _refreshData();
              },
              child: const Text('Batalkan', style: TextStyle(color: Colors.redAccent)),
            ),
          ],
          TextButton(
            onPressed: () => Navigator.pop(context),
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


  //Show ulasan
  void _showUlasanDialog(TransaksiCod tx) {
    final formKey = GlobalKey<FormState>();
    final komentarController = TextEditingController();
    int selectedRating = 5;
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: bgCream,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Beri Ulasan',
            style: TextStyle(fontWeight: FontWeight.bold, color: darkCharcoal),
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
                          star <= selectedRating ? Icons.star : Icons.star_border,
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
                        reviewer: tx.buyer,
                        reviewee: tx.seller,
                        rating: selectedRating,
                        komentar: komentarController.text.trim(),
                        createdAt: DateTime.now(),
                        updatedAt: DateTime.now(),
                      );

                      try {
                        final ok = await TransaksiService.createUlasan(newUlasan);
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

  Widget _buildUlasanSection({String? transaksiId}) {
    return FutureBuilder<List<Ulasan>>(
      future: TransaksiService.fetchUlasan(transaksiId: transaksiId),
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
        // TODO: Filter into 'Diberikan' (r.reviewer == currentUserId) and
        // 'Diterima' (r.reviewee == currentUserId) once auth/user session is ready.
        final allReviews = snapshot.data ?? [];
        final reviews = transaksiId != null && transaksiId.isNotEmpty
            ? allReviews.where((r) => r.transaksi.toString() == transaksiId.toString()).toList()
            : allReviews;
        if (reviews.isEmpty) {
          return const Center(
            child: Text(
              'Belum ada ulasan.',
              style: TextStyle(color: Colors.black54),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reviews.length,
          itemBuilder: (context, index) => _buildUlasanCard(reviews[index]),
        );
      },
    );
  }
  Widget _buildUlasanCard(Ulasan r) {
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
                  '${r.reviewer} → ${r.reviewee}',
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