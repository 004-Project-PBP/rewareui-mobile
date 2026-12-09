import 'package:material_ui/material_ui.dart';

import '../../models/brand.dart';
import '../../services/brand_service.dart';
import '../../theme.dart';

class BrandDetailPage extends StatefulWidget {
  const BrandDetailPage({super.key, required this.brand, this.sessionCookie});

  final Brand brand;
  final String? sessionCookie;

  @override
  State<BrandDetailPage> createState() => _BrandDetailPageState();
}

class _BrandDetailPageState extends State<BrandDetailPage> {
  late Brand _brand = widget.brand;
  bool _togglingFollow = false;

  Future<void> _refresh() async {
    try {
      final fresh = await BrandService.fetchBrandDetail(
        _brand.id,
        sessionCookie: widget.sessionCookie,
      );
      if (!mounted) {
        return;
      }
      setState(() => _brand = fresh);
    } on Exception catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _toggleFollow() async {
    final cookie = widget.sessionCookie;
    if (cookie == null || cookie.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan login terlebih dahulu untuk mengikuti brand.'),
        ),
      );
      return;
    }

    setState(() => _togglingFollow = true);
    try {
      final updated = await BrandService.toggleFollow(
        _brand.id,
        sessionCookie: cookie,
      );
      if (!mounted) {
        return;
      }
      setState(() => _brand = updated);
    } on Exception catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) {
        setState(() => _togglingFollow = false);
      }
    }
  }

  String _formatIdr(int amount) {
    final digits = amount.toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buf.write('.');
      }
      buf.write(digits[i]);
    }
    return 'Rp$buf';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = _brand.name.isNotEmpty ? _brand.name[0].toUpperCase() : '?';
    final hasPrices = _brand.retailPriceMin > 0 || _brand.retailPriceMax > 0;

    return Scaffold(
      appBar: AppBar(title: Text(_brand.name)),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Palette.cream,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: _brand.logoUrl != null
                      ? Image.network(
                          _brand.logoUrl!,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Center(
                            child: Text(
                              initial,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 24,
                                color: Palette.ink,
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(
                            initial,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 24,
                              color: Palette.ink,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_brand.name, style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Palette.cream,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _brand.brandType,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Palette.inkSoft,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${_brand.followerCount} pengikut',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Follow / Unfollow Action
            SizedBox(
              width: double.infinity,
              child: _brand.isFollowed
                  ? OutlinedButton.icon(
                      onPressed: _togglingFollow ? null : _toggleFollow,
                      icon: _togglingFollow
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Mengikuti'),
                    )
                  : FilledButton.icon(
                      onPressed: _togglingFollow ? null : _toggleFollow,
                      icon: _togglingFollow
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Ikuti Brand'),
                    ),
            ),
            const SizedBox(height: 24),

            // Retail Reference Prices
            Text('Harga Referensi Retail', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Palette.paper,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Palette.line),
              ),
              child: hasPrices
                  ? Row(
                      children: [
                        Expanded(
                          child: _PriceColumn(
                            label: 'Minimum',
                            value: _formatIdr(_brand.retailPriceMin),
                          ),
                        ),
                        Container(width: 1, height: 36, color: Palette.line),
                        Expanded(
                          child: _PriceColumn(
                            label: 'Maksimum',
                            value: _formatIdr(_brand.retailPriceMax),
                          ),
                        ),
                      ],
                    )
                  : Text(
                      'Belum ada data harga referensi retail untuk brand ini.',
                      style: theme.textTheme.bodySmall,
                    ),
            ),

            // Categories
            if (_brand.categories.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text('Kategori', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in _brand.categories)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Palette.cream,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        category,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Palette.ink,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PriceColumn extends StatelessWidget {
  const _PriceColumn({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Palette.inkSoft,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Palette.ink,
          ),
        ),
      ],
    );
  }
}
