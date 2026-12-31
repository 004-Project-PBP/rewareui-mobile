import 'package:material_ui/material_ui.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

import '../models/listing.dart';
import '../models/profile.dart' show codPointChoices;
import '../services/auth_service.dart' show ApiException;
import '../services/listing_service.dart';

/// Parses "75000" or "75.000"; null when the text is not a whole number.
int? parseAmount(String? text) {
  final t = (text ?? '').trim();
  if (!RegExp(r'^(\d+|\d{1,3}([.,]\d{3})+)$').hasMatch(t)) return null;
  return int.tryParse(t.replaceAll(RegExp('[.,]'), ''));
}

class ListingFormPage extends StatefulWidget {
  const ListingFormPage({super.key, required this.service, this.existing});
  final ListingService service;
  final Listing? existing;

  @override
  State<ListingFormPage> createState() => _ListingFormPageState();
}

class _ListingFormPageState extends State<ListingFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _desc = TextEditingController(text: widget.existing?.description);
  late final _price =
      TextEditingController(text: widget.existing?.price.toString());
  late final _stock =
      TextEditingController(text: (widget.existing?.stock ?? 1).toString());

  Map<String, dynamic>? _options;
  String? _loadError;
  int? _brand;
  int? _category;
  String _size = 'M';
  String _condition = 'good';
  String? _cod;
  bool _saving = false;
  Uint8List? _photoBytes;
  String? _photoName;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  int? _idByName(dynamic list, String? name) {
    if (name == null) return null;
    for (final m in (list as List)) {
      if (m['name'] == name) return m['id'] as int;
    }
    return null;
  }

  Future<void> _loadOptions() async {
    try {
      final o = await widget.service.fetchOptions();
      final ex = widget.existing;
      if (!mounted) return;
      setState(() {
        _options = o;
        if (ex != null) {
          _brand = _idByName(o['brands'], ex.brandName);
          _category = _idByName(o['categories'], ex.categoryName);
          if (ex.size.isNotEmpty) _size = ex.size;
          for (final c in (o['conditions'] as List)) {
            if (c['label'] == ex.conditionLabel) _condition = c['value'] as String;
          }
          if (codPointChoices.containsValue(ex.codPoint)) _cod = ex.codPoint;
        }
      });
    } on ApiException catch (err) {
      if (!mounted) return;
      setState(() => _loadError = err.message);
    }
  }

  Future<void> _pickPhoto() async {
    final f = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      imageQuality: 80,
    );
    if (f == null) return;
    final bytes = await f.readAsBytes();
    if (!mounted) return;
    setState(() {
      _photoBytes = bytes;
      _photoName = f.name;
    });
  }

  Widget _photoPicker() {
    final existingUrl = widget.existing?.photo;
    Widget child;
    if (_photoBytes != null) {
      child = Image.memory(_photoBytes!, fit: BoxFit.cover);
    } else if (existingUrl != null && existingUrl.isNotEmpty) {
      child = Image.network(existingUrl, fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined));
    } else {
      child = const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_photo_alternate_outlined, size: 40),
          SizedBox(height: 4),
          Text('Tambah foto'),
        ],
      );
    }
    return InkWell(
      onTap: _pickPhoto,
      borderRadius: BorderRadius.circular(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 180,
          width: double.infinity,
          color: Colors.grey.shade200,
          child: child,
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final body = <String, dynamic>{
      'title': _title.text.trim(),
      'description': _desc.text.trim(),
      'brand': _brand,
      'category': _category,
      'size': _size,
      'condition': _condition,
      'price': parseAmount(_price.text),
      'stock': parseAmount(_stock.text),
      'cod_point': _cod,
    };
    try {
      if (widget.existing == null) {
        await widget.service.create(body,
            photo: _photoBytes, photoName: _photoName);
      } else {
        await widget.service.update(widget.existing!.id, body,
            photo: _photoBytes, photoName: _photoName);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (err) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(err.message)));
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

  String? _number(String? v) {
    final n = parseAmount(v);
    if (n == null) return 'Isi dengan angka';
    return n < 1 ? 'Harus lebih dari 0' : null;
  }

  List<DropdownMenuItem<int>> _idItems(dynamic list) => (list as List)
      .map<DropdownMenuItem<int>>((m) => DropdownMenuItem(
          value: m['id'] as int, child: Text(m['name'] as String)))
      .toList();

  List<DropdownMenuItem<String>> _valueItems(dynamic list) => (list as List)
      .map<DropdownMenuItem<String>>((m) => DropdownMenuItem(
          value: m['value'] as String, child: Text(m['label'] as String)))
      .toList();

  @override
  Widget build(BuildContext context) {
    final o = _options;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Tambah listing' : 'Edit listing'),
      ),
      body: o == null
          ? Center(
              child: _loadError != null
                  ? Text(_loadError!)
                  : const CircularProgressIndicator(),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _photoPicker(),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _title,
                    decoration: const InputDecoration(labelText: 'Judul'),
                    validator: _required,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _desc,
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: _brand,
                    decoration: InputDecoration(
                      labelText: 'Brand',
                      helperText: (o['brands'] as List).isEmpty
                          ? 'Belum ada data brand di server'
                          : null,
                    ),
                    items: _idItems(o['brands']),
                    onChanged: (v) => _brand = v,
                    validator: (v) => v == null ? 'Pilih brand' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: _category,
                    decoration: InputDecoration(
                      labelText: 'Kategori',
                      helperText: (o['categories'] as List).isEmpty
                          ? 'Belum ada data kategori di server'
                          : null,
                    ),
                    items: _idItems(o['categories']),
                    onChanged: (v) => _category = v,
                    validator: (v) => v == null ? 'Pilih kategori' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _size,
                    decoration: const InputDecoration(labelText: 'Ukuran'),
                    items: _valueItems(o['sizes']),
                    onChanged: (v) => _size = v ?? _size,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _condition,
                    decoration: const InputDecoration(labelText: 'Kondisi'),
                    items: _valueItems(o['conditions']),
                    onChanged: (v) => _condition = v ?? _condition,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _price,
                    decoration: const InputDecoration(
                        labelText: 'Harga (Rp)', prefixText: 'Rp '),
                    keyboardType: TextInputType.number,
                    validator: _number,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _stock,
                    decoration: const InputDecoration(labelText: 'Stok'),
                    keyboardType: TextInputType.number,
                    validator: _number,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _cod,
                    decoration: const InputDecoration(labelText: 'Titik COD'),
                    items: codPointChoices.values
                        .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                        .toList(),
                    onChanged: (v) => _cod = v,
                    validator: (v) => v == null ? 'Pilih titik COD' : null,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _submit,
                    child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
                  ),
                ],
              ),
            ),
    );
  }
}