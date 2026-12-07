import 'package:material_ui/material_ui.dart';

import '../models/profile.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import 'auth/login_page.dart';
import 'profile/edit_profile_page.dart';

/// "Profil" tab: login screen when signed out, profile view when signed in.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.auth});
  final AuthService auth;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) {
        if (auth.restoring) {
          return Scaffold(
            appBar: AppBar(title: const Text('Profil')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (!auth.loggedIn) return LoginPage(auth: auth);
        return ProfileView(auth: auth);
      },
    );
  }
}

class ProfileView extends StatelessWidget {
  const ProfileView({super.key, required this.auth});
  final AuthService auth;

  void _snack(BuildContext context, String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _addBrand(BuildContext context) async {
    final taken = auth.brands.map((b) => b.brand).toSet();
    final options = brandChoices.where((b) => !taken.contains(b)).toList();
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: options.isEmpty
            ? const Padding(padding: EdgeInsets.all(24), child: Text('Semua brand sudah jadi favoritmu.'))
            : ListView(
                shrinkWrap: true,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Pilih brand favorit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  for (final b in options)
                    ListTile(
                      leading: _BrandDot(b),
                      title: Text(b),
                      onTap: () => Navigator.pop(ctx, b),
                    ),
                ],
              ),
      ),
    );
    if (picked == null || !context.mounted) return;
    try {
      await auth.addBrand(picked);
    } on ApiException catch (e) {
      if (context.mounted) _snack(context, e.message);
    }
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text('Kamu harus login lagi untuk mengakses profilmu.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (ok == true) await auth.logout();
  }

  int _filled(UserProfile p) => [
        p.displayName.isNotEmpty,
        p.faculty.isNotEmpty,
        p.batch != null,
        p.phone.isNotEmpty,
        p.codPoint.isNotEmpty,
      ].where((x) => x).length;

  @override
  Widget build(BuildContext context) {
    final p = auth.profile!;
    final theme = Theme.of(context);
    final filled = _filled(p);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, navBarClearance),
            children: [
              SwingIn(
                child: HangTag(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 42,
                        backgroundColor: Palette.greenBg,
                        foregroundColor: Palette.green,
                        backgroundImage: p.photoUrl.isEmpty ? null : NetworkImage(p.photoUrl),
                        onBackgroundImageError: p.photoUrl.isEmpty ? null : (_, _) {},
                        child: p.photoUrl.isEmpty
                            ? Text(
                                p.name.isEmpty ? '?' : p.name[0].toUpperCase(),
                                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                              )
                            : null,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        p.name,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 2),
                      Text(p.email, textAlign: TextAlign.center, style: const TextStyle(color: Palette.inkSoft)),
                      const SizedBox(height: 14),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Pill(roleLabels[p.role] ?? p.role, bg: Palette.highlight),
                          if (p.isVerified)
                            const Pill('Terverifikasi', bg: Palette.greenBg, fg: Palette.green, icon: Icons.verified),
                          if (p.isComplete)
                            const Pill('Profil lengkap', bg: Palette.oliveBg, fg: Palette.olive, icon: Icons.check_circle),
                        ],
                      ),
                      const SizedBox(height: 20),
                      StitchMeter(done: filled, total: 5),
                      const SizedBox(height: 8),
                      Text(
                        filled == 5 ? 'Semua data terisi.' : '$filled dari 5 data terisi',
                        style: const TextStyle(color: Palette.inkSoft, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
              if (!p.isComplete) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Palette.oliveBg, borderRadius: BorderRadius.circular(14)),
                  child: const Row(children: [
                    Icon(Icons.info_outline, color: Palette.olive),
                    SizedBox(width: 12),
                    Expanded(child: Text('Lengkapi profilmu supaya mudah dihubungi saat COD.', style: TextStyle(height: 1.35))),
                  ]),
                ),
              ],
              const SizedBox(height: 24),
              SectionTitle(
                'Data diri',
                trailing: TextButton.icon(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit profil'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => EditProfilePage(auth: auth)),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Palette.line),
                ),
                child: Column(children: [
                  _InfoRow(Icons.school_outlined, 'Fakultas', facultyChoices[p.faculty]),
                  const Divider(indent: 56),
                  _InfoRow(Icons.calendar_today_outlined, 'Angkatan', p.batch?.toString()),
                  const Divider(indent: 56),
                  _InfoRow(Icons.phone_outlined, 'Nomor kontak', p.phone),
                  const Divider(indent: 56),
                  _InfoRow(Icons.place_outlined, 'Titik COD favorit', codPointChoices[p.codPoint]),
                ]),
              ),
              const SizedBox(height: 28),
              SectionTitle(
                'Brand favorit',
                trailing: TextButton.icon(
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah'),
                  onPressed: () => _addBrand(context),
                ),
              ),
              const SizedBox(height: 8),
              if (auth.brands.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Palette.line),
                  ),
                  child: const Text(
                    'Belum ada brand favorit.',
                    style: TextStyle(color: Palette.inkSoft),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final b in auth.brands)
                      InputChip(
                        key: Key('brand-${b.brand}'),
                        avatar: _BrandDot(b.brand),
                        label: Text(b.brand),
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: Palette.line),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        deleteButtonTooltipMessage: 'Hapus ${b.brand}',
                        onDeleted: () async {
                          try {
                            await auth.removeBrand(b);
                          } on ApiException catch (e) {
                            if (context.mounted) _snack(context, e.message);
                          }
                        },
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandDot extends StatelessWidget {
  const _BrandDot(this.brand);
  final String brand;

  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: 14,
        backgroundColor: Palette.cream,
        child: Text(
          brand[0].toUpperCase(),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Palette.ink),
        ),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final empty = value == null || value!.isEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Icon(icon, color: Palette.green, size: 22),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: Palette.inkSoft, fontSize: 13)),
            const SizedBox(height: 2),
            Text(
              empty ? '-' : value!,
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: empty ? Palette.inkSoft : Palette.ink),
            ),
          ]),
        ),
      ]),
    );
  }
}
