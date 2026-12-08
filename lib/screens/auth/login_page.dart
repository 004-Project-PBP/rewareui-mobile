import 'package:material_ui/material_ui.dart';

import '../../services/auth_service.dart';
import '../../theme.dart';
import '../../widgets/auth_widgets.dart';
import '../../widgets/brand_widgets.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.auth});
  final AuthService auth;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _busy = false;
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.auth.login(_email.text, _password.text);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
    if (mounted) setState(() => _busy = false);
  }

  void _register() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RegisterPage(auth: widget.auth)),
      );

  @override
  Widget build(BuildContext context) {
    var i = 0;
    Widget step(Widget w) => StaggerIn(index: i++, child: w);

    return Scaffold(
      key: const Key('login-page'),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      step(const Padding(
                        padding: EdgeInsets.only(left: 4, bottom: 16),
                        child: Align(alignment: Alignment.centerLeft, child: Wordmark(size: 22)),
                      )),
                      step(const AuthHero()),
                      const SizedBox(height: 28),
                      step(const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: AuthHeadline(lead: 'Selamat datang', strong: 'kembali', icon: Icons.waving_hand_rounded),
                      )),
                      const SizedBox(height: 10),
                      step(const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          'Masuk untuk jual-beli preloved dan atur jadwal COD dengan sesama mahasiswa UI.',
                          style: TextStyle(color: Palette.inkSoft, fontSize: 15, height: 1.45),
                        ),
                      )),
                      const SizedBox(height: 28),
                      step(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        const FieldLabel('Email UI'),
                        TextFormField(
                          key: const Key('login-email'),
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          autofillHints: const [AutofillHints.email],
                          onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                          decoration: const InputDecoration(
                            hintText: 'nama.kamu@ui.ac.id',
                            prefixIcon: Icon(Icons.alternate_email_rounded),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Email wajib diisi.' : null,
                        ),
                      ])),
                      const SizedBox(height: 18),
                      step(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        const FieldLabel('Password'),
                        TextFormField(
                          key: const Key('login-password'),
                          controller: _password,
                          focusNode: _passwordFocus,
                          obscureText: _hide,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          decoration: InputDecoration(
                            hintText: 'Masukkan password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              tooltip: _hide ? 'Tampilkan password' : 'Sembunyikan password',
                              icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => _hide = !_hide),
                            ),
                          ),
                          validator: (v) => (v == null || v.isEmpty) ? 'Password wajib diisi.' : null,
                          onFieldSubmitted: (_) => _submit(),
                        ),
                      ])),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: _error == null
                            ? const SizedBox(width: double.infinity)
                            : Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: AuthErrorBox(_error!, key: const Key('login-error')),
                              ),
                      ),
                      const SizedBox(height: 24),
                      step(PrimaryAction(label: 'Masuk', busy: _busy, onPressed: _submit)),
                      const SizedBox(height: 18),
                      step(const OrDivider(text: 'belum punya akun?')),
                      const SizedBox(height: 18),
                      step(SecondaryAction(
                        key: const Key('login-register'),
                        label: 'Buat akun baru',
                        icon: Icons.person_add_alt_1_rounded,
                        onPressed: _busy ? null : _register,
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
