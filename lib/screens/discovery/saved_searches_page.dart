import 'package:material_ui/material_ui.dart';
import '../../state/discovery_store.dart';

class SavedSearchesPage extends StatefulWidget {
  const SavedSearchesPage({super.key});

  @override
  State<SavedSearchesPage> createState() => _SavedSearchesPageState();
}

class _SavedSearchesPageState extends State<SavedSearchesPage> {
  final _store = DiscoveryStore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pencarian tersimpan', style: TextStyle(color: Color(0xFFEFEEEA))),
        backgroundColor: const Color(0xFF1F1F1F),
        foregroundColor: const Color(0xFFEFEEEA),
      ),
      body: AnimatedBuilder(
        animation: _store,
        builder: (context, _) {
          final items = _store.savedSearches;
          if (items.isEmpty) {
            return const Center(
                child: Text('Belum ada pencarian tersimpan.',
                    style: TextStyle(color: Color(0xFF4A4A4A))));
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final s = items[index];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Color(0xFFE8E8E8)))),
                child: InkWell(
                  onTap: () => Navigator.pushNamed(context, '/katalog'),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.label, style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(
                              '${s.keyword.isNotEmpty ? s.keyword : "(tanpa kata kunci)"} · diperbarui ${_fmt(s.updatedAt)}',
                              style: const TextStyle(
                                  color: Color(0xFF4A4A4A), fontSize: 12)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _store.removeSavedSearch(s.id),
                      ),
                    ],
                  ),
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
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }
}