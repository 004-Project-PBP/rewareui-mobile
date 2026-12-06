import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../theme.dart';
import '../../widgets/brand_widgets.dart';

const _seenKey = 'onboarding_seen';

Future<bool> onboardingSeen() async =>
    (await SharedPreferences.getInstance()).getBool(_seenKey) ?? false;

Future<void> markOnboardingSeen() async =>
    (await SharedPreferences.getInstance()).setBool(_seenKey, true);

/// Where the user wants to go after onboarding.
enum OnboardingExit { browse, signIn }

class _Row {
  const _Row(this.title, this.sub, this.gradient);
  final String title, sub;
  final Gradient gradient;
}

class _Slide {
  const _Slide({
    required this.top,
    required this.left,
    required this.right,
    required this.bottom,
    required this.badge,
    required this.badgeGradient,
    required this.hero,
    required this.chips,
    required this.screenTitle,
    required this.rows,
  });
  final String top, left, right, bottom;
  final IconData badge;
  final Gradient badgeGradient;
  final Gradient hero;
  final List<(IconData, String)> chips;
  final String screenTitle;
  final List<_Row> rows;
}

const _slides = [
  _Slide(
    top: 'Thrift baju',
    left: 'preloved',
    right: 'kampus',
    bottom: 'tanpa ongkir',
    badge: Icons.checkroom_rounded,
    badgeGradient: Palette.sunsetGradient,
    hero: Palette.skyGradient,
    chips: [(Icons.school_rounded, 'Khusus mahasiswa UI'), (Icons.verified_rounded, 'Penjual terverifikasi')],
    screenTitle: 'Lapak',
    rows: [
      _Row('Kemeja Flanel Uniqlo', 'Rp85.000 · Size M', Palette.sunsetGradient),
      _Row("Jaket Denim Levi's", 'Rp150.000 · Size L', Palette.oceanGradient),
      _Row('Hoodie Zara Oversize', 'Rp120.000 · Size XL', LinearGradient(colors: [Color(0xFFFFB86B), Color(0xFFFF7A2F)])),
    ],
  ),
  _Slide(
    top: 'Ketemu dan',
    left: 'bayar',
    right: 'COD',
    bottom: 'di titik kampus',
    badge: Icons.place_rounded,
    badgeGradient: Palette.oceanGradient,
    hero: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF5B9BFF), Color(0xFFA9CCFF), Color(0xFFE6F0FF)],
    ),
    chips: [(Icons.payments_rounded, 'Bayar saat barang di tangan'), (Icons.schedule_rounded, 'Atur jadwal sendiri')],
    screenTitle: 'Transaksi COD',
    rows: [
      _Row('Balairung UI', 'Hari ini · 15.30', Palette.oceanGradient),
      _Row('Perpustakaan Pusat', 'Besok · 10.00', LinearGradient(colors: [Color(0xFF8EC5FF), Color(0xFF3B82F6)])),
      _Row('Fasilkom Gedung Baru', 'Jumat · 13.00', Palette.sunsetGradient),
    ],
  ),
  _Slide(
    top: 'Simpan',
    left: 'brand',
    right: 'favorit',
    bottom: 'dan pencarianmu',
    badge: Icons.favorite_rounded,
    badgeGradient: LinearGradient(colors: [Color(0xFFFF5F6D), Color(0xFFFF9A5A)]),
    hero: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFB98A), Color(0xFFFFD9BF), Color(0xFFC9DEFF)],
    ),
    chips: [(Icons.bookmark_rounded, 'Pencarian tersimpan'), (Icons.auto_awesome_rounded, 'Rekomendasi sesuai gaya')],
    screenTitle: 'Wishlist',
    rows: [
      _Row('Zara', '12 item baru minggu ini', Palette.sunsetGradient),
      _Row('Uniqlo', '8 item baru minggu ini', Palette.oceanGradient),
      _Row('H&M', '5 item baru minggu ini', LinearGradient(colors: [Color(0xFFFFC299), Color(0xFFFF7A2F)])),
    ],
  ),
];

/// First-run intro. Calls [onDone] with where the user wants to go next.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.onDone});
  final ValueChanged<OnboardingExit> onDone;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  bool get _last => _page == _slides.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() => _controller.nextPage(duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.paper,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 12, 4),
              child: Row(children: [
                const Wordmark(size: 22),
                const Spacer(),
                AnimatedOpacity(
                  opacity: _last ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: TextButton(
                    onPressed: _last ? null : () => widget.onDone(OnboardingExit.browse),
                    style: TextButton.styleFrom(foregroundColor: Palette.inkSoft),
                    child: const Text('Lewati'),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => _SlideView(_slides[i]),
              ),
            ),
            const SizedBox(height: 4),
            _Dots(count: _slides.length, index: _page),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              child: AnimatedSize(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton(
                      key: const Key('onboarding-next'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      onPressed: _last ? () => widget.onDone(OnboardingExit.browse) : _next,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Flexible(child: Text(_last ? 'Mulai jelajah' : 'Lanjut', overflow: TextOverflow.ellipsis)),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, size: 20),
                      ]),
                    ),
                    if (_last) ...[
                      const SizedBox(height: 10),
                      FilledButton.tonal(
                        key: const Key('onboarding-signin'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                          backgroundColor: Palette.cream,
                          foregroundColor: Palette.ink,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        onPressed: () => widget.onDone(OnboardingExit.signIn),
                        child: const Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.mail_outline_rounded, size: 20),
                          SizedBox(width: 8),
                          Flexible(child: Text('Masuk dengan email UI', overflow: TextOverflow.ellipsis)),
                        ]),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});
  final int count, index;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Halaman ${index + 1} dari $count',
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 6,
              width: i == index ? 22 : 6,
              decoration: BoxDecoration(
                color: i == index ? Palette.ink : Palette.line,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
        ]),
      );
}

class _SlideView extends StatelessWidget {
  const _SlideView(this.slide);
  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    const size = 36.0;
    const big = TextStyle(fontSize: size, fontWeight: FontWeight.w800, letterSpacing: -1.4, height: 1.08);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Expanded(child: _Hero(slide)),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(slide.top, style: big.copyWith(color: Palette.inkFaint)),
              Row(children: [
                Text(slide.left, style: big.copyWith(color: Palette.ink)),
                const SizedBox(width: 8),
                GradientBadge(icon: slide.badge, gradient: slide.badgeGradient, size: size * 1.05),
                const SizedBox(width: 8),
                Flexible(child: Text(slide.right, style: big.copyWith(color: Palette.ink), overflow: TextOverflow.fade, softWrap: false)),
              ]),
              Text(slide.bottom, style: big.copyWith(color: Palette.inkFaint)),
            ]),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Gradient panel with a phone mockup peeking up from the bottom and floating chips on top.
class _Hero extends StatelessWidget {
  const _Hero(this.slide);
  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(gradient: slide.hero, borderRadius: BorderRadius.circular(32)),
      child: LayoutBuilder(builder: (context, c) {
        final phoneW = (c.maxWidth * 0.66).clamp(180.0, 260.0);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            // soft light blobs
            Positioned(
              top: -40,
              left: -30,
              child: _Blob(size: c.maxWidth * 0.7, color: Colors.white.withValues(alpha: 0.35)),
            ),
            Positioned(
              bottom: -60,
              right: -40,
              child: _Blob(size: c.maxWidth * 0.6, color: Colors.white.withValues(alpha: 0.25)),
            ),
            // phone, anchored to the bottom and cut off by the panel
            Positioned(
              top: c.maxHeight * 0.2,
              bottom: -40,
              left: (c.maxWidth - phoneW) / 2,
              width: phoneW,
              child: _PhoneMock(slide),
            ),
            // floating chips
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Column(children: [
                _Chip(slide.chips[0], tilt: -0.025),
                const SizedBox(height: 6),
                Transform.translate(offset: const Offset(18, 0), child: _Chip(slide.chips[1], tilt: 0.02)),
              ]),
            ),
          ],
        );
      }),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      );
}

class _Chip extends StatelessWidget {
  const _Chip(this.data, {this.tilt = 0});
  final (IconData, String) data;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final (icon, text) = data;
    return Transform.rotate(
      angle: tilt,
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 16, offset: Offset(0, 6))],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(color: Palette.ink, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 15, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Palette.ink)),
          ),
        ]),
      ),
    );
  }
}

class _PhoneMock extends StatelessWidget {
  const _PhoneMock(this.slide);
  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Palette.ink,
        borderRadius: BorderRadius.circular(34),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 30, offset: Offset(0, 16))],
      ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // status bar + dynamic island
              Row(children: [
                const Text('9:41', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.clip),
                const Spacer(),
                Container(width: 54, height: 16, decoration: BoxDecoration(color: Palette.ink, borderRadius: BorderRadius.circular(10))),
                const Spacer(),
                const Icon(Icons.signal_cellular_alt_rounded, size: 11),
                const SizedBox(width: 2),
                const Icon(Icons.battery_full_rounded, size: 11),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Flexible(
                  child: Text(slide.screenTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: Palette.blueBg, borderRadius: BorderRadius.circular(6)),
                  child: const Text('UI', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Palette.blue)),
                ),
                const Spacer(),
                const CircleAvatar(radius: 10, backgroundColor: Palette.cream, child: Icon(Icons.person_rounded, size: 12, color: Palette.inkSoft)),
              ]),
              const SizedBox(height: 10),
              Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: Palette.cream, borderRadius: BorderRadius.circular(10)),
                child: const Row(children: [
                  Icon(Icons.search_rounded, size: 13, color: Palette.inkSoft),
                  SizedBox(width: 6),
                  Text('Cari di lapak', style: TextStyle(fontSize: 10.5, color: Palette.inkSoft)),
                ]),
              ),
              const SizedBox(height: 10),
              Container(
                height: 74,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(gradient: slide.badgeGradient, borderRadius: BorderRadius.circular(14)),
                child: Row(children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(slide.chips[0].$2, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 3),
                        const Text('Lihat semua', style: TextStyle(color: Colors.white70, fontSize: 9.5, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  Icon(slide.badge, color: Colors.white.withValues(alpha: 0.9), size: 30),
                ]),
              ),
              const SizedBox(height: 12),
              for (final r in slide.rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(children: [
                    Container(width: 40, height: 40, decoration: BoxDecoration(gradient: r.gradient, borderRadius: BorderRadius.circular(10))),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(r.sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Palette.inkSoft)),
                        ],
                      ),
                    ),
                    const Icon(Icons.more_horiz_rounded, size: 14, color: Palette.inkFaint),
                  ]),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
