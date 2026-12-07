import 'package:material_ui/material_ui.dart';

import '../../models/profile.dart';
import '../../services/auth_service.dart';
import '../../theme.dart';
import '../../widgets/auth_widgets.dart';
import '../../widgets/brand_widgets.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.auth});
  final AuthService auth;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _role = 'buyer';
  bool _busy = false;
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.auth.register(
        fullName: _name.text,
        email: _email.text,
        role: _role,
        password: _password.text,
      );
      // Registered and logged in: drop back to the root, which now shows the profile.
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    String? required(String? v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi.' : null;
    var i = 0;
    Widget step(Widget w) => StaggerIn(index: i++, child: w);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Wordmark(size: 20),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      step(const AuthHero(
                        height: 168,
                        caption: 'Gratis untuk mahasiswa UI',
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFFFB98A), Color(0xFFFFD9BF), Color(0xFFC9DEFF)],
                        ),
                      )),
                      const SizedBox(height: 24),
                      step(const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: AuthHeadline(
                          lead: 'Buat akun',
                          strong: 'reware',
                          icon: Icons.auto_awesome_rounded,
                          gradient: Palette.oceanGradient,
                        ),
                      )),
                      const SizedBox(height: 10),
                      step(const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          'Pakai email UI-mu supaya pembeli dan penjual tahu kamu satu kampus.',
                          style: TextStyle(color: Palette.inkSoft, fontSize: 15, height: 1.45),
                        ),
                      )),
                      const SizedBox(height: 24),
                      step(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        const FieldLabel('Daftar sebagai'),
                        Row(children: [
                          for (final e in roleLabels.entries) ...[
                            Expanded(
                              child: _RoleCard(
                                key: Key('register-role-${e.key}'),
                                label: e.value,
                                hint: e.key == 'seller' ? 'Jual barang' : 'Cari barang',
                                icon: e.key == 'seller' ? Icons.storefront_rounded : Icons.shopping_bag_rounded,
                                gradient: e.key == 'seller' ? Palette.sunsetGradient : Palette.oceanGradient,
                                selected: _role == e.key,
                                onTap: () => setState(() => _role = e.key),
                              ),
                            ),
                            if (e.key != roleLabels.keys.last) const SizedBox(width: 12),
                          ],
                        ]),
                      ])),
                      const SizedBox(height: 18),
                      step(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        const FieldLabel('Nama lengkap'),
                        TextFormField(
                          key: const Key('register-name'),
                          controller: _name,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.name],
                          decoration: const InputDecoration(hintText: 'Nama sesuai SIAK', prefixIcon: Icon(Icons.person_outline_rounded)),
                          validator: required,
                        ),
                      ])),
                      const SizedBox(height: 18),
                      step(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        const FieldLabel('Email UI'),
                        TextFormField(
                          key: const Key('register-email'),
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(hintText: 'nama.kamu@ui.ac.id', prefixIcon: Icon(Icons.alternate_email_rounded)),
                          validator: (v) {
                            if (required(v) != null) return 'Wajib diisi.';
                            return v!.trim().toLowerCase().endsWith('@ui.ac.id') ? null : 'Email wajib berakhiran @ui.ac.id.';
                          },
                        ),
                      ])),
                      const SizedBox(height: 18),
                      step(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        const FieldLabel('Password'),
                        TextFormField(
                          key: const Key('register-password'),
                          controller: _password,
                          obscureText: _hide,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.newPassword],
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            hintText: 'Buat password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              tooltip: _hide ? 'Tampilkan password' : 'Sembunyikan password',
                              icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => _hide = !_hide),
                            ),
                          ),
                          validator: required,
                        ),
                      ])),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: _error == null
                            ? const SizedBox(width: double.infinity)
                            : Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: AuthErrorBox(_error!, key: const Key('register-error')),
                              ),
                      ),
                      const SizedBox(height: 24),
                      step(PrimaryAction(label: 'Daftar', busy: _busy, onPressed: _submit)),
                      const SizedBox(height: 14),
                      step(Center(
                        child: TextButton(
                          onPressed: () => Navigator.maybePop(context),
                          child: const Text.rich(TextSpan(
                            text: 'Sudah punya akun? ',
                            style: TextStyle(color: Palette.inkSoft, fontWeight: FontWeight.w500),
                            children: [TextSpan(text: 'Masuk', style: TextStyle(color: Palette.ink, fontWeight: FontWeight.w700))],
                          )),
                        ),
                      )),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.gradient,
    required this.selected,
    required this.onTap,
  });
  final String label, hint;
  final IconData icon;
  final Gradient gradient;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$label, $hint',
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selected ? Colors.white : Palette.cream,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: selected ? Palette.ink : Colors.transparent, width: 1.5),
            ),
            child: Row(children: [
              GradientBadge(icon: icon, gradient: gradient, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                  Text(hint, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Palette.inkSoft, fontSize: 12)),
                ]),
              ),
              AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: const Icon(Icons.check_circle_rounded, size: 18, color: Palette.ink),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
