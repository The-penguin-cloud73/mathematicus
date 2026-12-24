import 'dart:math';
import 'package:flutter/material.dart';

/// Chunky, rounded, bright look for the whole app.
ThemeData funTheme(Color seed, Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(24));
  final button = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(64, 52)),
    shape: WidgetStatePropertyAll(shape),
    textStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: brightness == Brightness.light
        ? const Color(0xFFE3F6FF)
        : const Color(0xFF14213D),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.primaryContainer,
      centerTitle: true,
    ),
    pageTransitionsTheme: PageTransitionsTheme(builders: {
      for (final p in TargetPlatform.values) p: const ZoomPageTransitionsBuilder(),
    }),
    sliderTheme: const SliderThemeData(
      trackHeight: 14,
      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 20),
      overlayShape: RoundSliderOverlayShape(overlayRadius: 32),
    ),
    cardTheme: CardThemeData(shape: shape, elevation: 3),
    filledButtonTheme: FilledButtonThemeData(style: button),
    elevatedButtonTheme: ElevatedButtonThemeData(style: button),
  );
}

enum Mood { hello, happy, oops }

/// Pip the owl: bounces whenever the message changes, with confetti on success.
class Buddy extends StatefulWidget {
  final Mood mood;
  final String message;
  const Buddy({super.key, this.mood = Mood.hello, required this.message});

  @override
  State<Buddy> createState() => _BuddyState();
}

class _BuddyState extends State<Buddy> with SingleTickerProviderStateMixin {
  late final AnimationController _idle =
      AnimationController(vsync: this, duration: const Duration(seconds: 3));
  int _taps = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the system "reduce motion" setting.
    if (MediaQuery.disableAnimationsOf(context)) {
      _idle.stop();
    } else if (!_idle.isAnimating) {
      _idle.repeat();
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mood = widget.mood;
    final message = widget.message;
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      key: ValueKey('$mood$message$_taps'),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 850),
      builder: (context, t, _) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Transform.translate(
            offset: Offset(0, -18 * sin(t * pi * 2).abs() * (1 - t)),
            child: GestureDetector(
              onTap: () => setState(() => _taps++),
              child: AnimatedBuilder(
                animation: _idle,
                builder: (context, _) => Transform.translate(
                  offset: Offset(0, 3 * sin(_idle.value * pi * 2)),
                  child: CustomPaint(
                    size: const Size(76, 76),
                    painter: _Owl(mood, t, _idle.value > 0.94),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: scheme.primary, width: 3),
              ),
              child: Text(message,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Owl extends CustomPainter {
  final Mood mood;
  final double t;
  final bool blink;
  _Owl(this.mood, this.t, this.blink);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    final body = Paint()..color = const Color(0xFF8E5BD9);
    final white = Paint()..color = Colors.white;
    final dark = Paint()..color = const Color(0xFF2B1B47);
    final orange = Paint()..color = const Color(0xFFFF9F1C);
    canvas.drawPath(
        Path()
          ..moveTo(14, 40)
          ..lineTo(18, 4)
          ..lineTo(48, 24)
          ..lineTo(82, 4)
          ..lineTo(86, 40),
        body);
    canvas.drawOval(const Rect.fromLTWH(10, 16, 80, 80), body);
    canvas.drawOval(const Rect.fromLTWH(27, 56, 46, 38),
        Paint()..color = const Color(0xFFE9D8FF));
    for (final x in [33.0, 67.0]) {
      canvas.drawCircle(Offset(x, 43), 17, white);
      if (mood == Mood.happy || blink) {
        canvas.drawArc(
            Rect.fromCircle(center: Offset(x, 47), radius: 9),
            pi,
            pi,
            false,
            Paint()
              ..color = dark.color
              ..style = PaintingStyle.stroke
              ..strokeWidth = 5);
      } else {
        canvas.drawCircle(Offset(x, mood == Mood.oops ? 48 : 43), 8, dark);
        canvas.drawCircle(Offset(x + 3, mood == Mood.oops ? 45 : 40), 3, white);
      }
    }
    canvas.drawPath(
        Path()
          ..moveTo(42, 56)
          ..lineTo(58, 56)
          ..lineTo(50, 68),
        orange);
    if (mood == Mood.happy && t < 1) {
      const colors = [Colors.pink, Colors.amber, Colors.lightBlue, Colors.green];
      for (var i = 0; i < 24; i++) {
        final angle = i * pi / 12;
        final r = t * (60 + (i % 3) * 35);
        canvas.drawCircle(
            Offset(50 + cos(angle) * r, 50 + sin(angle) * r + 50 * t * t),
            5 * (1 - t),
            Paint()..color = colors[i % 4]);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Owl old) => old.t != t || old.mood != mood || old.blink != blink;
}

/// Squishes a little while pressed. Taps still reach the child.
class Bouncy extends StatefulWidget {
  final Widget child;
  const Bouncy({super.key, required this.child});

  @override
  State<Bouncy> createState() => _BouncyState();
}

class _BouncyState extends State<Bouncy> {
  bool _down = false;
  void _set(bool v) => setState(() => _down = v);

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => _set(true),
        onPointerUp: (_) => _set(false),
        onPointerCancel: (_) => _set(false),
        child: AnimatedScale(
          scale: _down ? 0.95 : 1,
          duration: const Duration(milliseconds: 120),
          child: widget.child,
        ),
      );
}

/// Pops the child in with a small overshoot.
class PopIn extends StatelessWidget {
  final Widget child;
  const PopIn({super.key, required this.child});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.6, end: 1),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutBack,
        builder: (context, v, c) => Transform.scale(scale: v, child: c),
        child: child,
      );
}

/// Big touch-friendly number pad that types into [controller].
class NumberPad extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onDone;
  const NumberPad({super.key, required this.controller, required this.onDone});

  void _type(String digit) {
    if (controller.text.length < 4) controller.text += digit;
  }

  void _erase() {
    final text = controller.text;
    if (text.isNotEmpty) controller.text = text.substring(0, text.length - 1);
  }

  Widget _key(Widget label, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.all(5),
        child: Bouncy(
          child: FilledButton.tonal(
            style: FilledButton.styleFrom(
              minimumSize: const Size(80, 64),
              padding: EdgeInsets.zero,
            ),
            onPressed: onTap,
            child: label,
          ),
        ),
      );

  Widget _digit(String d) =>
      _key(Text(d, style: const TextStyle(fontSize: 28)), () => _type(d));

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in const ['123', '456', '789'])
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [for (final d in row.split('')) _digit(d)],
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _key(const Icon(Icons.backspace_outlined, semanticLabel: 'Erase'), _erase),
              _digit('0'),
              _key(const Icon(Icons.check_rounded, size: 34, semanticLabel: 'Check'), onDone),
            ],
          ),
        ],
      );
}