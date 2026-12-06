import 'package:material_ui/material_ui.dart';

class TransactionPage extends StatelessWidget {
  const TransactionPage({super.key});

  // RewareUI Web Color Palette
  static const Color bgCream = Color(0xFFF7F8F3);
  static const Color darkCharcoal = Color(0xFF1E1E1E);
  static const Color borderGray = Color(0xFFDADCD6);
  static const Color oliveBg = Color(0xFFDDE7D3);
  static const Color oliveText = Color(0xFF2F4F2F);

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
            //  Riwayat Transaksi
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Top Action Button (matches "+ Usulkan Produk Baru" on web)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // TODO: Navigate to Ajukan COD form
                    },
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

                // Example Transaction Cards 
                _buildTransactionCard(
                  title: 'Jaket Denim Vintage Shiori',
                  status: 'DIAJUKAN',
                  price: 'Rp 120.000',
                  location: 'Perpustakaan Pusat UI',
                  date: '22 Nov 2026 · 14:00',
                ),
                const SizedBox(height: 12),
                _buildTransactionCard(
                  title: 'Kemeja Flanel Uniqlo',
                  status: 'SELESAI',
                  price: 'Rp 85.000',
                  location: 'Fasilkom UI (Gedung Baru)',
                  date: '18 Nov 2026 · 11:30',
                ),
              ],
            ),

            // TAB 2: Titik COD
            ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                Card(
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                    side: BorderSide(color: borderGray),
                  ),
                  child: ListTile(
                    leading: Icon(Icons.location_on, color: darkCharcoal),
                    title: Text(
                      'Perpustakaan Pusat UI',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('Depan pintu masuk utama'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionCard({
    required String title,
    required String status,
    required String price,
    required String location,
    required String date,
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
            price,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: darkCharcoal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'COD: $location · $date',
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: darkCharcoal,
                  side: const BorderSide(color: borderGray),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Detail'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {},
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
          ),
        ],
      ),
    );
  }
}