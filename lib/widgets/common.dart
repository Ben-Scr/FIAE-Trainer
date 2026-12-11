import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/stats.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';

/// Macht ein beliebiges Kind antippbar und gibt Rückmeldung beim Drücken:
/// Das Element schrumpft kurz auf 97 % und federt beim Loslassen zurück.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.scale = 0.97,
    this.haptic = true,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool value) {
    if (widget.onTap == null || _down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _set(true),
          onTapCancel: () => _set(false),
          onTapUp: (_) => _set(false),
          onTap: enabled
              ? () {
                  if (widget.haptic) HapticFeedback.selectionClick();
                  widget.onTap!();
                }
              : null,
          child: AnimatedScale(
            scale: _down ? widget.scale : 1,
            duration: AppMotion.press,
            curve: Curves.easeOut,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

enum ButtonKind { primary, tonal, outline }

/// Hauptbutton der App. Beschriftung in Bold, 54 px hoch, Icon optional
/// links. Deaktiviert wird er blasser, die Farbe blendet weich über.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = ButtonKind.primary,
    this.color,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ButtonKind kind;
  final Color? color;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? theme.colorScheme.primary;
    final enabled = onPressed != null;

    final Color background;
    final Color foreground;
    Border? border;
    switch (kind) {
      case ButtonKind.primary:
        // Flach und in beiden Designs im selben kräftigen Ton: kein
        // Schein, kein aufgehelltes Pastell im dunklen Design.
        background = enabled
            ? (color ?? AppColors.primary)
            : theme.colorScheme.outlineVariant;
        foreground = enabled
            ? Colors.white
            : theme.colorScheme.onSurfaceVariant;
      case ButtonKind.tonal:
        background = accent.withValues(alpha: 0.12);
        foreground = accent;
      case ButtonKind.outline:
        background = Colors.transparent;
        foreground = theme.colorScheme.onSurface;
        border = Border.all(
          color: theme.colorScheme.outlineVariant,
          width: 1.5,
        );
    }

    return Pressable(
      onTap: onPressed,
      child: AnimatedContainer(
        // Der Schlüssel sorgt dafür, dass nur der Wechsel aktiv/inaktiv
        // animiert wird und nicht der Wechsel zwischen hell und dunkel.
        key: ValueKey(theme.brightness),
        duration: AppMotion.quick,
        height: 52,
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: background,
          border: border,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 22, color: foreground),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge!.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ruhige Fläche mit abgerundeten Ecken. Im hellen Design hebt sie sich
/// allein durch die Farbe vom Hintergrund ab, im dunklen zusätzlich durch
/// eine feine Linie.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.borderColor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final edge =
        borderColor ??
        (theme.brightness == Brightness.dark
            ? scheme.outlineVariant
            : Colors.transparent);
    // Bewusst kein AnimatedContainer: Karten in gerade unsichtbaren Tabs
    // würden nach einem Wechsel des Designs sonst beim ersten Anzeigen von
    // der alten Farbe überblenden und kurz weiß aufblitzen.
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? scheme.surface,
        borderRadius: BorderRadius.circular(AppSpace.radius),
        border: Border.all(color: edge),
      ),
      child: child,
    );
    return onTap == null
        ? card
        : Pressable(onTap: onTap, scale: 0.98, child: card);
  }
}

/// Fortschrittsbalken mit drei Anteilen: sicher, in Arbeit, neu.
/// Änderungen laufen animiert ein.
class MasteryBar extends StatelessWidget {
  const MasteryBar({
    super.key,
    required this.progress,
    required this.color,
    this.height = 8,
  });

  final Progress progress;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final track = Theme.of(context).colorScheme.outlineVariant;
    return Semantics(
      label: context.l10n.progressSummarySemantic(
        secure: progress.secure,
        learning: progress.learning,
        fresh: progress.fresh,
      ),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(
          begin: Offset.zero,
          end: Offset(progress.secureShare, progress.learningShare),
        ),
        duration: AppMotion.slow,
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: SizedBox(
            height: height,
            child: CustomPaint(
              painter: _MasteryPainter(
                secure: value.dx,
                learning: value.dy,
                color: color,
                track: track,
              ),
              size: Size.infinite,
            ),
          ),
        ),
      ),
    );
  }
}

class _MasteryPainter extends CustomPainter {
  _MasteryPainter({
    required this.secure,
    required this.learning,
    required this.color,
    required this.track,
  });

  final double secure;
  final double learning;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = track);
    final secureWidth = size.width * secure;
    final learningWidth = size.width * learning;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, secureWidth + learningWidth, size.height),
      Paint()..color = color.withValues(alpha: 0.38),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, secureWidth, size.height),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_MasteryPainter old) =>
      old.secure != secure ||
      old.learning != learning ||
      old.color != color ||
      old.track != track;
}

/// Ring, der sich animiert bis zum Wert [value] (0 bis 1) füllt.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.color,
    required this.child,
    this.size = 96,
    this.stroke = 9,
  });

  final double value;
  final Color color;
  final Widget child;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final track = Theme.of(context).colorScheme.outlineVariant;
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
        duration: AppMotion.slow,
        curve: Curves.easeOutCubic,
        builder: (context, v, inner) => CustomPaint(
          painter: _RingPainter(
            value: v,
            color: color,
            track: track,
            stroke: stroke,
          ),
          child: Center(child: inner),
        ),
        child: child,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.color,
    required this.track,
    required this.stroke,
  });

  final double value;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, base..color = track);
    if (value > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * value,
        false,
        base..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// Suchfeld mit Lupe links. Sobald Text eingegeben ist, erscheint rechts
/// ein X zum Leeren.
class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hint,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: theme.textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
        cursorColor: scheme.primary,
        decoration: InputDecoration(
          hintText: hint ?? context.l10n.searchHint,
          hintStyle: theme.textTheme.bodyLarge!.copyWith(
            color: scheme.onSurfaceVariant,
          ),
          filled: true,
          fillColor: scheme.surface,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 24,
            color: scheme.onSurfaceVariant,
          ),
          suffixIcon: AnimatedSwitcher(
            duration: AppMotion.quick,
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: value.text.isEmpty
                ? const SizedBox.shrink(key: ValueKey('leer'))
                : IconButton(
                    key: const ValueKey('x'),
                    tooltip: context.l10n.searchClear,
                    icon: Icon(
                      Icons.close_rounded,
                      size: 22,
                      color: scheme.onSurfaceVariant,
                    ),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
          ),
          enabledBorder: border(scheme.outlineVariant, 1),
          focusedBorder: border(scheme.primary, 2),
        ),
      ),
    );
  }
}

/// Streak-Flamme. Grau, solange keine Serie läuft. Erreicht man das
/// Tagesziel, pulsiert sie einmal. Je länger die Serie ([streak]), desto
/// größer wird sie und desto kräftiger leuchtet sie, siehe [streakTier].
/// Mit [alive] flackert sie ab der ersten Stufe ruhig weiter.
class StreakFlame extends StatefulWidget {
  const StreakFlame({
    super.key,
    required this.active,
    this.size = 24,
    this.streak = 0,
    this.alive = false,
  });

  final bool active;
  final double size;
  final int streak;
  final bool alive;

  @override
  State<StreakFlame> createState() => _StreakFlameState();
}

class _StreakFlameState extends State<StreakFlame>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
    value: 1,
  );
  late final AnimationController _flicker = AnimationController(vsync: this);
  bool _reduceMotion = false;

  int get _tier => widget.active ? streakTier(widget.streak) : 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncFlicker();
  }

  @override
  void didUpdateWidget(StreakFlame old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active && !_reduceMotion) {
      _pulse.forward(from: 0);
    }
    _syncFlicker();
  }

  /// Höhere Stufen flackern schneller.
  void _syncFlicker() {
    final tier = _tier;
    if (!widget.alive || tier == 0 || _reduceMotion) {
      _flicker.stop();
      return;
    }
    final duration = Duration(milliseconds: 2000 - 250 * tier);
    if (_flicker.isAnimating && _flicker.duration == duration) return;
    _flicker.duration = duration;
    _flicker.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    _flicker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grey = Theme.of(context).colorScheme.onSurfaceVariant
        .withValues(alpha: 0.45);
    final tier = _tier;
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_pulse, _flicker]),
        builder: (context, child) {
          final breath = Curves.easeInOut.transform(_flicker.value);
          final pop = 0.6 + 0.4 * Curves.elasticOut.transform(_pulse.value);
          final scale =
              pop * (1 + 0.05 * tier) * (1 + (0.02 + 0.012 * tier) * breath);
          return CustomPaint(
            painter: tier == 0
                ? null
                : _FlameGlowPainter(tier: tier, strength: 0.7 + 0.3 * breath),
            // Die Flamme wächst vom Fuß aus nach oben.
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          );
        },
        child: SvgPicture.asset(
          'assets/images/flame.svg',
          width: widget.size,
          height: widget.size,
          colorFilter: widget.active
              ? null
              : ColorFilter.mode(grey, BlendMode.srcIn),
        ),
      ),
    );
  }
}

/// Weicher Schein hinter der Flamme. Er ragt bewusst über die Fläche der
/// Flamme hinaus und wird mit jeder Stufe größer und kräftiger.
class _FlameGlowPainter extends CustomPainter {
  _FlameGlowPainter({required this.tier, required this.strength});

  final int tier;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.56);
    final radius = size.width * (0.66 + 0.08 * tier);
    final alpha = (0.14 + 0.06 * tier) * strength;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.flame.withValues(alpha: alpha),
            AppColors.flame.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(_FlameGlowPainter old) =>
      old.tier != tier || old.strength != strength;
}

/// Kleines farbiges Etikett, z. B. für Fach oder Kategorie.
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(7),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium!
                .copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}

/// Icon in der Farbe des Fachs, ohne Hintergrundfläche. Die feste Breite
/// sorgt dafür, dass Texte daneben in einer Flucht stehen.
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size * 0.64,
    height: size,
    child: Align(
      alignment: Alignment.centerLeft,
      child: Icon(icon, color: color, size: size * 0.58),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 28, bottom: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.titleLarge),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Icons der Kategorien. Der Name kommt aus den Fragen-Dateien.
IconData categoryIcon(String name) => switch (name) {
  'lan' => Icons.lan_rounded,
  'shield' => Icons.shield_rounded,
  'memory' => Icons.memory_rounded,
  'chart' => Icons.insights_rounded,
  'loop' => Icons.loop_rounded,
  'checklist' => Icons.checklist_rounded,
  'schema' => Icons.schema_rounded,
  'verified' => Icons.verified_rounded,
  'layers' => Icons.layers_rounded,
  'code' => Icons.code_rounded,
  'category' => Icons.category_rounded,
  'database' => Icons.storage_rounded,
  'school' => Icons.school_rounded,
  'gavel' => Icons.gavel_rounded,
  'groups' => Icons.groups_rounded,
  'health' => Icons.health_and_safety_rounded,
  'business' => Icons.business_rounded,
  'devices' => Icons.devices_rounded,
  'public' => Icons.public_rounded,
  _ => Icons.menu_book_rounded,
};

IconData subjectIcon(String id) => switch (id) {
  'ap1' => Icons.desktop_windows_rounded,
  'planung' => Icons.architecture_rounded,
  'algorithmen' => Icons.terminal_rounded,
  'wiso' => Icons.balance_rounded,
  _ => Icons.menu_book_rounded,
};
