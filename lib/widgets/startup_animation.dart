import 'package:material_ui/material_ui.dart';

/// Kurze Animation beim Kaltstart: Das App-Symbol setzt sich zusammen, die
/// Karten fächern auf, der Blitz schlägt ein, dann gibt die Fläche den Blick
/// auf die App frei.
///
/// Damit das nicht stört:
///  - Sie läuft nur einmal pro App-Start, nicht beim Zurückkehren.
///  - Die App darunter ist von Anfang an aufgebaut, nichts wird verzögert.
///  - Ein Tipp blendet sofort aus.
///  - Mit „Bewegung reduzieren“ entfällt sie ganz.
class StartupAnimation extends StatefulWidget {
  const StartupAnimation({super.key, required this.child});

  final Widget child;

  static const duration = Duration(milliseconds: 1300);

  @override
  State<StartupAnimation> createState() => _StartupAnimationState();
}

class _StartupAnimationState extends State<StartupAnimation>
    with SingleTickerProviderStateMixin {
  /// Ab diesem Anteil der Laufzeit blendet die Fläche aus.
  static const _fadeStart = 0.8;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: StartupAnimation.duration,
  );

  Animation<double> _part(double from, double to, Curve curve) =>
      CurvedAnimation(
        parent: _controller,
        curve: Interval(from, to, curve: curve),
      );

  late final _tileIn = _part(0, 0.22, Curves.easeOutBack);
  late final _tileFade = _part(0, 0.14, Curves.easeOut);
  late final _fan = _part(0.12, 0.5, Curves.easeOutBack);
  late final _bolt = _part(0.38, 0.6, Curves.easeOut);
  late final _name = _part(0.4, 0.62, Curves.easeOut);
  late final _out = _part(_fadeStart, 1, Curves.easeInCubic);

  bool _started = false;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _done = true;
      return;
    }
    // Über den Status statt über das Future von forward(): Das Future wird
    // nie fertig, wenn ein Tipp die Animation neu ansetzt.
    _controller
      ..addStatusListener((status) {
        if (status.isCompleted && mounted) setState(() => _done = true);
      })
      ..forward();
  }

  void _skip() {
    if (_controller.value < _fadeStart) _controller.forward(from: _fadeStart);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Die App liegt immer an derselben Stelle im Baum, damit sie ihren
    // Zustand behält, wenn die Fläche darüber verschwindet.
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (!_done)
          ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _skip,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => Opacity(
                  opacity: 1 - _out.value,
                  child: ColoredBox(
                    color: theme.scaffoldBackgroundColor,
                    child: Center(
                      child: Transform.scale(
                        scale: 1 + 0.12 * _out.value,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Opacity(
                              opacity: _tileFade.value,
                              child: Transform.scale(
                                scale: 0.8 + 0.2 * _tileIn.value,
                                child: CustomPaint(
                                  size: const Size.square(112),
                                  painter: _LogoPainter(
                                    fan: _fan.value,
                                    bolt: _bolt.value,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Opacity(
                              opacity: _name.value,
                              child: Transform.translate(
                                offset: Offset(0, 8 * (1 - _name.value)),
                                child: Text(
                                  'FIAE Trainer',
                                  style: theme.textTheme.titleLarge!.copyWith(
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Das App-Symbol, gezeichnet auf einem Raster von 100 × 100: drei
/// aufgefächerte Lernkarten mit einem Blitz. Mit [fan] von 0 bis 1 fächern
/// die Karten aus einem Stapel auf, mit [bolt] erscheint der Blitz.
class _LogoPainter extends CustomPainter {
  _LogoPainter({required this.fan, required this.bolt});

  final double fan;
  final double bolt;

  static const _stack = Offset(52, 54);

  /// Mitte, Drehung in Grad und Farbe der Karten, von hinten nach vorn.
  static const _cards = [
    (Offset(40, 56), -22.0, Color(0xFFC79BF8)),
    (Offset(48, 48), -11.0, Color(0xFF9EA0FB)),
    (Offset(57, 54), 6.0, Color(0xFFFFFFFF)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    const frame = Rect.fromLTWH(0, 0, 100, 100);
    final tile = RRect.fromRectAndRadius(frame, const Radius.circular(23));
    canvas.drawRRect(
      tile,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5646F6), Color(0xFFB649F7)],
        ).createShader(frame),
    );
    canvas.clipRRect(tile);

    final card = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 46, height: 54),
      const Radius.circular(9),
    );
    final shadow = Paint()
      ..color = const Color(0x24000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    for (final (center, degrees, color) in _cards) {
      final at = Offset.lerp(_stack, center, fan)!;
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(degrees * fan * 3.141592653589793 / 180)
        ..drawRRect(card.shift(const Offset(0, 1.5)), shadow)
        ..drawRRect(card, Paint()..color = color)
        ..restore();
    }

    if (bolt <= 0) return;
    // Der Blitz kommt größer herein und setzt sich mit leichtem Schwung.
    const pivot = Offset(58, 56);
    final scale = 1.6 - 0.6 * Curves.easeOutBack.transform(bolt);
    final alpha = (bolt * 3).clamp(0.0, 1.0);
    final path = Path()
      ..moveTo(57, 29)
      ..lineTo(73, 30)
      ..lineTo(63, 47)
      ..lineTo(76, 48)
      ..lineTo(45, 85)
      ..lineTo(53, 59)
      ..lineTo(41, 58)
      ..close();
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFFFFD93B).withValues(alpha: alpha),
        const Color(0xFFFF8A1A).withValues(alpha: alpha),
      ],
    ).createShader(path.getBounds());
    canvas
      ..save()
      ..translate(pivot.dx, pivot.dy)
      ..scale(scale)
      ..translate(-pivot.dx, -pivot.dy)
      ..drawPath(
        path.shift(const Offset(0, 1.5)),
        Paint()
          ..color = Color.fromRGBO(120, 50, 0, 0.22 * alpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      )
      // Die Kontur in derselben Farbe rundet die Ecken ab.
      ..drawPath(
        path,
        Paint()
          ..shader = gradient
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(path, Paint()..shader = gradient)
      ..restore();
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.fan != fan || old.bolt != bolt;
}
