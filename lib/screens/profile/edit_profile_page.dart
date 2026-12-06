import 'package:material_ui/material_ui.dart';

import '../../models/profile.dart';
import '../../services/auth_service.dart';
import '../../theme.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required this.auth});
  final AuthService auth;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _display, _batch, _phone, _photo;
  late String _faculty, _codPoint;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.auth.profile!;
    _display = TextEditingController(text: p.displayName);
    _batch = TextEditingController(text: p.batch?.toString() ?? '');
    _phone = TextEditingController(text: p.phone);
    _photo = TextEditingController(text: p.photoUrl);
    _faculty = p.faculty;
    _codPoint = p.codPoint;
  }

  @override
  void dispose() {
    for (final c in [_display, _batch, _phone, _photo]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.auth.updateProfile({
        'display_name': _display.text.trim(),
        'faculty': _faculty,
        'batch': _batch.text.trim().isEmpty ? null : int.parse(_batch.text.trim()),
        'phone': _phone.text.trim(),
        'photo_url': _photo.text.trim(),
        'cod_point': _codPoint,
      });
      if (mounted) Navigator.pop(context);
      return;
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
    if (mounted) setState(() => _busy = false);
  }

  Widget _dropdown(String label, String value, Map<String, String> choices, ValueChanged<String> onChanged, Key key) {
    return DropdownButtonFormField<String>(
      key: key,
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem(value: '', child: Text('-')),
        for (final e in choices.entries) DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis)),
      ],
      onChanged: (v) => onChanged(v ?? ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('edit-display'),
                controller: _display,
                maxLength: 60,
                decoration: const InputDecoration(labelText: 'Nama tampilan', helperText: 'Nama yang dilihat pembeli dan penjual lain.', counterText: ''),
              ),
              gap,
              _dropdown('Fakultas', _faculty, facultyChoices, (v) => _faculty = v, const Key('edit-faculty')),
              gap,
              TextFormField(
                key: const Key('edit-batch'),
                controller: _batch,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Angkatan'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final n = int.tryParse(v.trim());
                  return (n == null || n < 1950 || n > 2100) ? 'Angkatan harus 1950-2100.' : null;
                },
              ),
              gap,
              TextFormField(
                key: const Key('edit-phone'),
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Nomor kontak', hintText: '081234567890', prefixIcon: Icon(Icons.phone_outlined)),
                validator: (v) => (v == null || v.trim().isEmpty || RegExp(r'^\+?\d{9,15}$').hasMatch(v.trim()))
                    ? null
                    : 'Nomor kontak berisi 9-15 angka, boleh diawali +.',
              ),
              gap,
              TextFormField(
                key: const Key('edit-photo'),
                controller: _photo,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(labelText: 'URL foto profil'),
              ),
              gap,
              _dropdown('Titik COD favorit', _codPoint, codPointChoices, (v) => _codPoint = v, const Key('edit-cod')),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  key: const Key('edit-error'),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Palette.redBg, borderRadius: BorderRadius.circular(12)),
                  child: Text(_error!, style: const TextStyle(color: Palette.red, height: 1.35)),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: _busy
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
