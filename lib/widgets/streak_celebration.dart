import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/stats.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import '../l10n/l10n.dart';

/// Feiert den Moment, in dem die Streak um einen Tag steigt: Die graue
/// Flamme entzündet sich, Funken fliegen, die Zahl rollt vom alten auf den
/// neuen Wert. Je höher die Streak, desto mehr Funken und desto weiter
/// fliegen sie. [highlight] nennt einen besonderen Anlass, siehe
/// [streakHighlight].
class StreakCelebration extends StatefulWidget {
  const StreakCelebration({
    super.key,
    required this.streak,
    required this.footer,
    this.highlight,
  });

  /// Die neue Streak, also bereits einschließlich heute.
  final int streak;
  final String footer;
  final String? highlight;

  @override
  State<StreakCelebration> createState() => _StreakCelebrationState();
}

class _StreakCelebrationState extends State<StreakCelebration>
    with SingleTickerProviderStateMixin {
  /// Anteil der Laufzeit, nach dem die Flamme zündet. Davor hat der
  /// Ergebnisring Zeit, sich zu füllen.
  static const _ignition = 0.25;
  static const double _flameSize = 48;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  )..addListener(_onTick);
  late final Animation<double> _burst = CurvedAnimation(
    parent: _controller,
    curve: const Interval(_ignition, 0.8),
  );
  late final Animation<double> _roll = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.3, 0.55, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _highlight = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.6, 0.85, curve: Curves.easeOut),
  );

  bool _started = false;
  bool _ignited = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Ohne Bewegung: gleich den Endzustand zeigen.
      _ignited = true;
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  void _onTick() {
    if (_ignited || _controller.value < _ignition) return;
    setState(() => _ignited = true);
    if (widget.highlight != null) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final streak = widget.streak;
    final highlight = widget.highlight;
    final tier = streakTier(streak);
    return Row(
      children: [
        SizedBox.square(
          dimension: _flameSize,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _burst,
                  builder: (context, _) => CustomPaint(
                    painter: _BurstPainter(
                      progress: _burst.value,
                      tier: tier,
                      sparks: 6 + 3 * tier + (highlight != null ? 4 : 0),
                    ),
                  ),
                ),
              ),
              StreakFlame(
                active: _ignited,
                streak: streak,
                alive: true,
                size: _flameSize,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.dailyGoalDone,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Semantics(
                label: context.l10n.streakLabel(n: streak),
                excludeSemantics: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    AnimatedBuilder(
                      animation: _roll,
                      builder: (context, _) => _RollingNumber(
                        from: streak - 1,
                        to: streak,
                        progress: _roll.value,
                        style: theme.textTheme.headlineMedium!,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        context.l10n.daysInARow(n: streak),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              if (highlight != null)
                FadeTransition(
                  opacity: _highlight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 2),
                    child: Text(highlight, style: theme.textTheme.labelLarge),
                  ),
                ),
              const SizedBox(height: 2),
              Text(widget.footer, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

/// Zahl, die von [from] auf [to] rollt: Die alte Zahl fährt nach oben
/// hinaus, die neue kommt von unten herein.
class _RollingNumber extends StatelessWidget {
  const _RollingNumber({
    required this.from,
    required this.to,
    required this.progress,
    required this.style,
  });

  final int from;
  final int to;
  final double progress;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: Stack(
      alignment: Alignment.center,
      children: [
        // Die alte Zahl bleibt unsichtbar stehen, damit sich die Breite am
        // Ende nicht ändert und der Text daneben nicht springt.
        FractionalTranslation(
          translation: Offset(0, -progress),
          child: Opacity(
            opacity: 1 - progress,
            child: Text('$from', style: style),
          ),
        ),
        FractionalTranslation(
          translation: Offset(0, 1 - progress),
          child: Opacity(
            opacity: progress,
            child: Text('$to', style: style),
          ),
        ),
      ],
    ),
  );
}

/// Funken und ein Ring, die sich von der Flamme aus ausbreiten und dabei
/// verblassen. Gemalt wird über die eigene Fläche hinaus.
class _BurstPainter extends CustomPainter {
  _BurstPainter({
    required this.progress,
    required this.tier,
    required this.sparks,
  });

  final double progress;
  final int tier;
  final int sparks;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = size.center(Offset.zero);
    final out = Curves.easeOutCubic.transform(progress);
    final fade = 1 - progress;
    final reach = size.width * (0.85 + 0.12 * tier);

    canvas.drawCircle(
      center,
      size.width * 0.3 + (reach * 0.85 - size.width * 0.3) * out,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * fade
        ..color = AppColors.flame.withValues(alpha: 0.45 * fade),
    );

    // Fester Startwert: Die Funken liegen in jedem Bild an derselben Stelle.
    final random = math.Random(7);
    for (var i = 0; i < sparks; i++) {
      final angle =
          math.pi * 2 * (i + random.nextDouble() * 0.6) / sparks - math.pi / 2;
      final distance =
          size.width * 0.3 +
          (reach * (0.7 + 0.5 * random.nextDouble()) - size.width * 0.3) * out;
      final radius = (1.8 + 1.8 * random.nextDouble()) * (1 - 0.5 * progress);
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * distance,
        radius,
        Paint()
          ..color = (i.isEven ? AppColors.flame : AppColors.learning)
              .withValues(alpha: fade),
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) =>
      old.progress != progress || old.tier != tier || old.sparks != sparks;
}
