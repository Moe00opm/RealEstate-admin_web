import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Palette: deep midnight navy, fresh teal and a warm gold accent.
// The old constant names are kept so every page keeps working unchanged.
// ---------------------------------------------------------------------------
const navy = Color(0xFF0A1F3C);
const navyDark = Color(0xFF061428);
const navySoft = Color(0xFF17395F);
const teal = Color(0xFF12B5A5);
const tealDark = Color(0xFF0B8F84);
const tealTint = Color(0xFFE3F7F4);
const gold = Color(0xFFD9A64A);
const goldTint = Color(0xFFFCF3E1);
const bg = Color(0xFFF3F7FA);
const ink = Color(0xFF0F2135);
const muted = Color(0xFF63798D);
const hairline = Color(0xFFE2EAF1);

const sidebarGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [navyDark, navy, Color(0xFF11405F)],
);

const brandGradient = LinearGradient(colors: [teal, Color(0xFF2FD6B8)]);

const pageGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFEFF5F9), bg],
);

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: navy, secondary: teal, tertiary: gold)
          .copyWith(surface: Colors.white, surfaceContainerLowest: Colors.white),
      scaffoldBackgroundColor: bg,
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: ink, fontSize: 14),
        bodySmall: TextStyle(color: muted),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: hairline)),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(22))),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tealDark,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: navy,
          side: const BorderSide(color: hairline),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: muted, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
      ),
      // Generous height and inner padding: this is what stops floating labels
      // from sitting on top of the field border.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        labelStyle: const TextStyle(color: muted, fontSize: 14),
        // White background behind the floating label so the field border never
        // shows through the label text.
        floatingLabelStyle: const TextStyle(color: tealDark, fontSize: 12.5, fontWeight: FontWeight.w600, backgroundColor: Colors.white),
        hintStyle: const TextStyle(color: Color(0xFF9DB0BE), fontSize: 13),
        helperStyle: const TextStyle(fontSize: 11.5),
        errorStyle: const TextStyle(fontSize: 11.5),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: hairline)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: hairline)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: teal, width: 1.8)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE05B5B))),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE05B5B), width: 1.8)),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: hairline)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: navy,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dataTableTheme: const DataTableThemeData(
        headingTextStyle: TextStyle(fontWeight: FontWeight.w700, color: navy, fontSize: 13),
        dataTextStyle: TextStyle(color: ink, fontSize: 13),
        headingRowColor: WidgetStatePropertyAll(Color(0xFFF6FAFC)),
        dividerThickness: 1,
      ),
      dividerTheme: const DividerThemeData(color: hairline, thickness: 1, space: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: teal, linearMinHeight: 10),
    );

/// Fade + slide entrance. Same feel as before, slightly softer curve, and it
/// honours the delay so cards arrive one after another.
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final double slide;
  const FadeSlideIn({super.key, required this.child, this.delay = Duration.zero, this.slide = .06});
  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));
  late final Animation<double> _f = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  late final Animation<Offset> _s = Tween<Offset>(begin: Offset(0, widget.slide), end: Offset.zero).animate(_f);

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _f, child: SlideTransition(position: _s, child: widget.child));
}

/// Wraps a card so it lifts and deepens its shadow when the pointer is over it.
class HoverLift extends StatefulWidget {
  final Widget child;
  final BorderRadius radius;
  const HoverLift({super.key, required this.child, this.radius = const BorderRadius.all(Radius.circular(20))});
  @override
  State<HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<HoverLift> {
  bool _on = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _on = true),
        onExit: (_) => setState(() => _on = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _on ? -2 : 0, 0),
          decoration: BoxDecoration(
            borderRadius: widget.radius,
            boxShadow: [
              BoxShadow(
                color: navy.withAlpha(_on ? 28 : 10),
                blurRadius: _on ? 26 : 14,
                offset: Offset(0, _on ? 12 : 6),
              ),
            ],
          ),
          child: widget.child,
        ),
      );
}

/// Progress bar that grows from zero the first time it appears.
class AnimatedProgress extends StatelessWidget {
  final double value;
  final double height;
  final Color color;
  final Color background;
  final int delayMs;
  const AnimatedProgress(this.value, {super.key, this.height = 12, this.color = teal, this.background = tealTint, this.delayMs = 0});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.isFinite ? value.clamp(0, 1).toDouble() : 0.0),
        duration: Duration(milliseconds: 750 + delayMs),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: LinearProgressIndicator(minHeight: height, value: v, color: color, backgroundColor: background),
        ),
      );
}

String money(num v) {
  final cents = (v * 100).round();
  final s = (cents.abs() ~/ 100).toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return '${cents < 0 ? '-' : ''}${b.toString()}.${(cents.abs() % 100).toString().padLeft(2, '0')} EGP';
}

Widget statusChip(String s) {
  final m = {
    'approved': const Color(0xFF1E9E5A), 'completed': const Color(0xFF1E9E5A), 'active': tealDark,
    'pending': const Color(0xFFD98700), 'rejected': const Color(0xFFD93F3F), 'overdue': const Color(0xFFD93F3F),
    'sold': const Color(0xFF4A6274),
  };
  final c = m[s] ?? muted;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
    decoration: BoxDecoration(color: c.withAlpha(26), borderRadius: BorderRadius.circular(20), border: Border.all(color: c.withAlpha(46))),
    child: Text(s, style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12)),
  );
}
