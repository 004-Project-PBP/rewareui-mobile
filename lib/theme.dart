import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Reware.ui palette: white canvas, near-black primary, blue/orange gradient accents.
class Palette {
  static const paper = Color(0xFFFFFFFF);
  static const cream = Color(0xFFF2F2F4); // soft grey fill
  static const ink = Color(0xFF111114);
  static const inkSoft = Color(0xFF6B6B73);
  static const inkFaint = Color(0xFFB4B4BC);
  static const line = Color(0xFFE6E6EA);
  static const blue = Color(0xFF3B82F6);
  static const blueBg = Color(0xFFE8F0FE);
  static const sky = Color(0xFF9CC9FF);
  static const orange = Color(0xFFFF7A2F);
  static const orangeBg = Color(0xFFFFEFE3);
  static const peach = Color(0xFFFFC299);
  static const red = Color(0xFFD92D20);
  static const redBg = Color(0xFFFEECEB);

  // Legacy names still used by older screens, remapped to the new palette.
  static const green = ink;
  static const greenBg = cream;
  static const olive = orange;
  static const oliveBg = orangeBg;
  static const highlight = orangeBg;

  static const skyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7DB4FF), Color(0xFFBFD9FF), Color(0xFFFFC9A3)],
  );
  static const sunsetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF5F6D), Color(0xFFFFA047)],
  );
  static const oceanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B82F6), Color(0xFF8EC5FF)],
  );
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Palette.blue,
    primary: Palette.ink,
    onPrimary: Colors.white,
    surface: Palette.paper,
    error: Palette.red,
  );
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: c, width: w),
      );
  const radius = 16.0;

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Palette.paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: Palette.paper,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: Palette.ink,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      iconTheme: IconThemeData(color: Palette.ink),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Palette.cream,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      hintStyle: const TextStyle(color: Palette.inkFaint, fontWeight: FontWeight.w400),
      prefixIconColor: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.focused) ? Palette.ink : Palette.inkSoft),
      suffixIconColor: Palette.inkSoft,
      border: border(Colors.transparent),
      enabledBorder: border(Colors.transparent),
      focusedBorder: border(Palette.ink, 1.5),
      errorBorder: border(Palette.red.withValues(alpha: 0.5)),
      focusedErrorBorder: border(Palette.red, 1.5),
      errorStyle: const TextStyle(color: Palette.red, fontWeight: FontWeight.w500),
      floatingLabelStyle: const TextStyle(color: Palette.ink, fontWeight: FontWeight.w600),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        backgroundColor: Palette.ink,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        foregroundColor: Palette.ink,
        side: const BorderSide(color: Palette.line, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Palette.ink,
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Palette.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Palette.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Palette.paper,
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 68,
      indicatorColor: Palette.ink,
      indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? Colors.white : Palette.inkSoft,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? Palette.green : Palette.inkSoft,
          )),
    ),
    dividerTheme: const DividerThemeData(color: Palette.line, thickness: 1, space: 1),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -1, color: Palette.ink),
      headlineMedium: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.8, color: Palette.ink),
      headlineSmall: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5, color: Palette.ink),
      titleLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.3, color: Palette.ink),
      titleMedium: TextStyle(fontWeight: FontWeight.w700, color: Palette.ink),
      bodyMedium: TextStyle(color: Palette.ink, height: 1.4),
      bodySmall: TextStyle(color: Palette.inkSoft, height: 1.35),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Palette.cream,
      selectedColor: Palette.ink,
      side: BorderSide.none,
      showCheckmark: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, color: Palette.ink),
      secondaryLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, color: Colors.white),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: Colors.white,
        selectedBackgroundColor: Palette.ink,
        selectedForegroundColor: Colors.white,
        side: const BorderSide(color: Palette.line),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: Colors.white,
      unselectedLabelColor: Palette.inkSoft,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
      labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      indicator: BoxDecoration(color: Palette.ink, borderRadius: BorderRadius.circular(14)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: Palette.ink),
  );
}

/// Bottom padding for scrolling pages so content clears the floating nav bar.
const navBarClearance = 112.0;

/// Shows the app at phone width with a soft backdrop when the window is wide (web/desktop).
Widget phoneFrame(BuildContext context, Widget? child) {
  return LayoutBuilder(builder: (context, c) {
    final desktopLike = kIsWeb ||
        const {TargetPlatform.windows, TargetPlatform.macOS, TargetPlatform.linux}.contains(defaultTargetPlatform);
    if (!desktopLike || c.maxWidth <= 600) return child!;
    final h = c.maxHeight.clamp(0.0, 920.0) - 32;
    return ColoredBox(
      color: const Color(0xFFE9EBF0),
      child: Center(
        child: Container(
          width: 420,
          height: h,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Palette.paper,
            borderRadius: BorderRadius.circular(36),
            boxShadow: const [BoxShadow(color: Color(0x24000000), blurRadius: 48, offset: Offset(0, 20))],
          ),
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(size: Size(420, h)),
            child: child!,
          ),
        ),
      ),
    );
  });
}
