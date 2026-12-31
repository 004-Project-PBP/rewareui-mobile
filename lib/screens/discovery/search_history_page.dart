import 'package:material_ui/material_ui.dart';
import '../../state/discovery_store.dart';

class SearchHistoryPage extends StatefulWidget {
  const SearchHistoryPage({super.key});

  @override
  State<SearchHistoryPage> createState() => _SearchHistoryPageState();
}

class _SearchHistoryPageState extends State<SearchHistoryPage> {
  final _store = DiscoveryStore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat pencarian', style: TextStyle(color: Color(0xFFEFEEEA))),
        backgroundColor: const Color(0xFF1F1F1F),
        foregroundColor: const Color(0xFFEFEEEA),
        actions: [
          TextButton(
            onPressed: () => _store.clearHistory(),
            child: const Text('Bersihkan semua',
                style: TextStyle(color: Color(0xFFEFEEEA))),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _store,
        builder: (context, _) {
          final items = _store.history;
          if (items.isEmpty) {
            return const Center(
                child: Text('Riwayat pencarian masih kosong.',
                    style: TextStyle(color: Color(0xFF4A4A4A))));
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final e = items[index];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Color(0xFFE8E8E8)))),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.keyword, style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text(_fmt(e.searchedAt), style: const TextStyle(
                              color: Color(0xFF4A4A4A), fontSize: 12)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _store.removeHistory(e.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _fmt(DateTime d) {
    const m = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${d.day} ${m[d.month - 1]} ${d.year}, '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }
}