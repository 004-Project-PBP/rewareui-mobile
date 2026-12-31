import 'package:material_ui/material_ui.dart';

class AdminStatsPage extends StatelessWidget {
  const AdminStatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik pencarian (Admin)', style: TextStyle(color: Color(0xFFEFEEEA))),
        backgroundColor: const Color(0xFF1F1F1F),
        foregroundColor: const Color(0xFFEFEEEA),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Statistik pencarian (Admin)',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            const Text('Kata kunci yang paling sering dicari oleh pengguna.',
                style: TextStyle(color: Color(0xFF4A4A4A), fontSize: 14)),
            const SizedBox(height: 24),
            const Text('Kata Kunci Teratas',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE8E8E8)),
                  borderRadius: BorderRadius.circular(8)),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                        color: Color(0xFFF8F7F4),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(8))),
                    child: const Row(children: [
                      Expanded(child: Text('Kata Kunci',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(child: Text('Jumlah',
                          style: TextStyle(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.right)),
                    ]),
                  ),
                  _statsRow('kemeja', 45),
                  _statsRow('kaos', 32),
                  _statsRow('sepatu', 28),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Koleksi Kurasi Aktif',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE8E8E8)),
                            borderRadius: BorderRadius.circular(8)),
                        child: Column(children: [
                          _infoRow('Pilihan Kampus', true),
                          _infoRow('Trending Items', false),
                        ]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 32),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Kata Kunci Diblokir',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE8E8E8)),
                            borderRadius: BorderRadius.circular(8)),
                        child: Column(children: [
                          _blockedRow('terlarang'),
                          _blockedRow('spam'),
                        ]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statsRow(String keyword, int count) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE8E8E8)))),
      child: Row(children: [
        Expanded(child: Text(keyword)),
        Expanded(child: Text('$count', textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w600))),
      ]),
    );
  }

  Widget _infoRow(String title, bool active) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
                color: active ? const Color(0xFFE9F1EB) : const Color(0xFFF1F1E9),
                borderRadius: BorderRadius.circular(999)),
            child: Text(active ? 'Aktif' : 'Nonaktif',
                style: TextStyle(
                    color: active ? const Color(0xFF3F7D55) : const Color(0xFF7D763F),
                    fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _blockedRow(String keyword) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(keyword),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
                color: const Color(0xFFF7E3E1), borderRadius: BorderRadius.circular(999)),
            child: const Text('Diblokir',
                style: TextStyle(color: Color(0xFFB3261E), fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}