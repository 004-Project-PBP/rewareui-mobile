import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'brand_widgets.dart';

/// Fades and lifts a child into place once, staggered by [index].
/// Finite on purpose: no repeating animation, so pumpAndSettle and battery stay happy.
class StaggerIn extends StatelessWidget {
  const StaggerIn({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return child;
    const base = 520;
    final total = base + index * 70;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(1 - base / total, 1, curve: Curves.easeOutCubic),
      builder: (_, t, c) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 14 * (1 - t)), child: c),
      ),
      child: child,
    );
  }
}

/// Gradient panel with three tilted product tags, the app's visual signature.
class AuthHero extends StatelessWidget {
  const AuthHero({super.key, this.height = 216, this.gradient = Palette.skyGradient, this.caption = 'Khusus email @ui.ac.id'});
  final double height;
  final Gradient gradient;
  final String caption;

  static const _tags = [
    ('Flanel', 'Rp85rb', Palette.sunsetGradient),
    ('Denim', 'Rp150rb', Palette.oceanGradient),
    ('Hoodie', 'Rp120rb', LinearGradient(colors: [Color(0xFFFFC299), Color(0xFFFF7A2F)])),
  ];

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(32)),
        child: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          // A tag is roughly 1.3x as tall as it is wide; keep all three inside the panel.
          final tagW = [w * 0.29, (height - 56) / 1.32, 128.0].reduce((a, b) => a < b ? a : b);
          final front = tagW * 1.1;
          final top = height - tagW * 1.32 - 12;
          return Stack(clipBehavior: Clip.none, children: [
            Positioned(top: -60, left: -40, child: _glow(w * 0.8, 0.45)),
            Positioned(bottom: -80, right: -50, child: _glow(w * 0.7, 0.3)),
            // back-left, back-right, then the front centre tag on top
            Positioned(left: w * 0.08, top: top + 14, child: _Tag(_tags[0], width: tagW, angle: -0.14)),
            Positioned(right: w * 0.08, top: top + 10, child: _Tag(_tags[2], width: tagW, angle: 0.12)),
            Positioned(left: (w - front) / 2, top: top - 4, child: _Tag(_tags[1], width: front, angle: 0.0)),
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.fromLTRB(6, 5, 12, 5),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(20)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(color: Palette.ink, shape: BoxShape.circle),
                    child: const Icon(Icons.school_rounded, size: 13, color: Colors.white),
                  ),
                  const SizedBox(width: 7),
                  Text(caption, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Palette.ink)),
                ]),
              ),
            ),
          ]);
        }),
      ),
    );
  }

  static Widget _glow(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [Colors.white.withValues(alpha: alpha), Colors.white.withValues(alpha: 0)]),
        ),
      );
}

class _Tag extends StatelessWidget {
  const _Tag(this.data, {required this.width, required this.angle});
  final (String, String, Gradient) data;
  final double width, angle;

  @override
  Widget build(BuildContext context) {
    final (title, price, gradient) = data;
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 22, offset: Offset(0, 10))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(14)),
              child: Stack(children: [
                Center(child: Icon(Icons.checkroom_rounded, color: Colors.white.withValues(alpha: 0.85), size: width * 0.36)),
                // punched hole, like a clothing tag
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), shape: BoxShape.circle),
                  ),
                ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(3, 7, 3, 2),
            child: Row(children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(gradient: gradient, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(price, maxLines: 1, overflow: TextOverflow.fade, softWrap: false,
                    semanticsLabel: '$title $price',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: -0.2, color: Palette.ink)),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Two-tone headline: faint lead line, then a bold line with a gradient icon badge.
class AuthHeadline extends StatelessWidget {
  const AuthHeadline({super.key, required this.lead, required this.strong, required this.icon, this.gradient = Palette.sunsetGradient});
  final String lead, strong;
  final IconData icon;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -1.3, height: 1.1);
    return Semantics(
      header: true,
      label: '$lead $strong',
      child: ExcludeSemantics(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(lead, style: style.copyWith(color: Palette.inkFaint)),
          Row(children: [
            Flexible(child: Text(strong, style: style.copyWith(color: Palette.ink))),
            const SizedBox(width: 10),
            GradientBadge(icon: icon, gradient: gradient, size: 36),
          ]),
        ]),
      ),
    );
  }
}

/// Label sitting above a field, instead of a floating label inside it.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Row(children: [
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Palette.ink))),
          ?trailing,
        ]),
      );
}

/// Red inline message box for server errors.
class AuthErrorBox extends StatelessWidget {
  const AuthErrorBox(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Palette.redBg, borderRadius: BorderRadius.circular(16)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.error_outline_rounded, color: Palette.red, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(message, style: const TextStyle(color: Palette.red, height: 1.35, fontWeight: FontWeight.w500))),
          ]),
        ),
      );
}

/// Thin rule with a word in the middle.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key, this.text = 'atau'});
  final String text;

  @override
  Widget build(BuildContext context) => Row(children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(text, style: const TextStyle(color: Palette.inkSoft, fontSize: 13)),
        ),
        const Expanded(child: Divider()),
      ]);
}

/// Black primary button with a trailing arrow and a busy state.
class PrimaryAction extends StatelessWidget {
  const PrimaryAction({super.key, required this.label, required this.onPressed, this.busy = false});
  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: busy ? null : onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          disabledBackgroundColor: Palette.ink.withValues(alpha: 0.7),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: busy
            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
            : Row(mainAxisSize: MainAxisSize.min, children: [
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, size: 20),
              ]),
      );
}

/// Grey secondary button.
class SecondaryAction extends StatelessWidget {
  const SecondaryAction({super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          backgroundColor: Palette.cream,
          foregroundColor: Palette.ink,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ]),
      );
}
