import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// "reware.ui" wordmark with a highlighter swipe behind the domain part.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w800,
      letterSpacing: -size * 0.04,
      color: Palette.ink,
      height: 1,
    );
    return Semantics(
      label: 'Reware.ui',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('reware', style: style),
            Container(
              padding: EdgeInsets.symmetric(horizontal: size * 0.1),
              transform: Matrix4.rotationZ(-0.03),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFBFD9FF), Color(0xFFFFC9A3)]),
                borderRadius: BorderRadius.circular(size * 0.12),
              ),
              child: Text('.ui', style: style),
            ),
          ],
        ),
      ),
    );
  }
}

/// White clothing tag: punched hole, string, stitched inner border.
class HangTag extends StatelessWidget {
  const HangTag({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 22),
          child: CustomPaint(
            foregroundPainter: _StitchPainter(),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 44, 20, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Palette.line),
                boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 10))],
              ),
              child: child,
            ),
          ),
        ),
        // punched hole + string
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: Palette.paper,
            shape: BoxShape.circle,
            border: Border.all(color: Palette.line, width: 2),
          ),
          child: Center(
            child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: Palette.olive, shape: BoxShape.circle)),
          ),
        ),
      ],
    );
  }
}

class _StitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Palette.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final rect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(9),
      const Radius.circular(17),
    );
    final path = Path()..addRRect(rect);
    for (final m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + 5, m.length)), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Swings once like a tag settling on a rail. Skipped when animations are off.
class SwingIn extends StatelessWidget {
  const SwingIn({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.09, end: 0),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.elasticOut,
      builder: (_, angle, c) => Transform.rotate(
        angle: angle,
        alignment: Alignment.topCenter,
        child: c,
      ),
      child: child,
    );
  }
}

/// Small rounded tag label.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.bg = Palette.cream, this.fg = Palette.ink, this.icon});
  final String text;
  final Color bg, fg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
          Text(text, style: TextStyle(color: fg, fontSize: 12.5, fontWeight: FontWeight.w600)),
        ]),
      );
}

/// Row of stitches, one per profile field.
class StitchMeter extends StatelessWidget {
  const StitchMeter({super.key, required this.done, required this.total});
  final int done, total;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$done dari $total data profil terisi',
        child: ExcludeSemantics(
          child: Row(children: [
            for (var i = 0; i < total; i++) ...[
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  height: 8,
                  decoration: BoxDecoration(
                    color: i < done ? Palette.green : Palette.cream,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              if (i < total - 1) const SizedBox(width: 6),
            ],
          ]),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
        ?trailing,
      ]);
}

/// Rounded square with a gradient fill and a white icon.
class GradientBadge extends StatelessWidget {
  const GradientBadge({super.key, required this.icon, this.gradient = Palette.sunsetGradient, this.size = 44});
  final IconData icon;
  final Gradient gradient;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(size * 0.3),
          boxShadow: [BoxShadow(color: gradient.colors.first.withValues(alpha: 0.35), blurRadius: size * 0.4, offset: Offset(0, size * 0.12))],
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.52),
      );
}

/// Large page header: title plus optional subtitle and trailing action.
class PageHeader extends StatelessWidget {
  const PageHeader(this.title, {super.key, this.subtitle, this.trailing});
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: const TextStyle(color: Palette.inkSoft, fontSize: 14.5)),
              ],
            ]),
          ),
          ?trailing,
        ]),
      );
}

/// Friendly placeholder for screens without content yet.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message, this.gradient = Palette.oceanGradient, this.action});
  final IconData icon;
  final String title, message;
  final Gradient gradient;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 24, 32, navBarClearance),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            GradientBadge(icon: icon, gradient: gradient, size: 64),
            const SizedBox(height: 20),
            Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Palette.inkSoft, height: 1.45)),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ]),
        ),
      );
}

/// White rounded surface with a hairline border.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap});
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Palette.line)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      );
}
