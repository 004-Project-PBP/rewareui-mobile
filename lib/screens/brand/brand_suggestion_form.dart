import 'package:material_ui/material_ui.dart';

import '../../models/brand.dart';
import '../../services/brand_service.dart';

class BrandSuggestionFormPage extends StatefulWidget {
  const BrandSuggestionFormPage({super.key, this.sessionCookie});
  final String? sessionCookie;

  @override
  State<BrandSuggestionFormPage> createState() =>
      _BrandSuggestionFormPageState();
}

class _BrandSuggestionFormPageState extends State<BrandSuggestionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _logoUrlController = TextEditingController();
  final _minPriceController = TextEditingController();
  final _maxPriceController = TextEditingController();

  String _brandType = Brand.brandTypes.first;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _logoUrlController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final cookie = widget.sessionCookie;
    if (cookie == null || cookie.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan login terlebih dahulu untuk mengusulkan brand.',
          ),
        ),
      );
      return;
    }

    final minPrice = int.tryParse(_minPriceController.text.trim()) ?? 0;
    final maxPrice = int.tryParse(_maxPriceController.text.trim()) ?? 0;

    setState(() => _submitting = true);
    try {
      final created = await BrandService.submitSuggestion(
        name: _nameController.text.trim(),
        brandType: _brandType,
        logoUrl: _logoUrlController.text.trim(),
        retailPriceMin: minPrice,
        retailPriceMax: maxPrice,
        sessionCookie: cookie,
      );
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Usulan terkirim'),
          content: Text(
            'Brand "${created.name}" berhasil diusulkan dan menunggu verifikasi.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (mounted) {
        Navigator.pop(context, true);
      }
    } on Exception catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Usulkan Brand')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text(
              'Usulan brand akan ditinjau terlebih dahulu sebelum tampil di katalog.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),

            // Nama Brand
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Brand',
                hintText: 'Contoh: Uniqlo, Erigo',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Nama brand tidak boleh kosong.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Tipe Brand
            DropdownButtonFormField<String>(
              initialValue: _brandType,
              decoration: const InputDecoration(labelText: 'Tipe Brand'),
              items: Brand.brandTypes
                  .map(
                    (type) => DropdownMenuItem(value: type, child: Text(type)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  setState(() => _brandType = v);
                }
              },
            ),
            const SizedBox(height: 14),

            // Logo URL (Opsional)
            TextFormField(
              controller: _logoUrlController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'URL Logo (opsional)',
                hintText: 'https://example.com/logo.png',
              ),
              validator: (v) {
                final text = v?.trim() ?? '';
                if (text.isEmpty) {
                  return null;
                }
                final uri = Uri.tryParse(text);
                if (uri == null ||
                    !(uri.isScheme('http') || uri.isScheme('https')) ||
                    uri.host.isEmpty) {
                  return 'Masukkan URL yang valid (http:// atau https://).';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Harga Referensi Retail (IDR)
            Text(
              'Harga Referensi Retail (IDR)',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _minPriceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Minimum',
                      hintText: '100000',
                    ),
                    validator: (v) {
                      final text = v?.trim() ?? '';
                      if (text.isEmpty) {
                        return null;
                      }
                      final parsed = int.tryParse(text);
                      if (parsed == null || parsed < 0) {
                        return 'Harus angka ≥ 0';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _maxPriceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Maksimum',
                      hintText: '500000',
                    ),
                    validator: (v) {
                      final text = v?.trim() ?? '';
                      if (text.isEmpty) {
                        return null;
                      }
                      final parsed = int.tryParse(text);
                      if (parsed == null || parsed < 0) {
                        return 'Harus angka ≥ 0';
                      }
                      final minVal =
                          int.tryParse(_minPriceController.text.trim()) ?? 0;
                      if (parsed > 0 && parsed < minVal) {
                        return 'Harus ≥ minimum';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Kirim Usulan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
