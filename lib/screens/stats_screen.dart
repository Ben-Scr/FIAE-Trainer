import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/stats.dart';
import '../models/app_data.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final content = ref.watch(contentProvider);
    final data = ref.watch(appStoreProvider);
    final now = ref.watch(clockProvider)();

    final total = totalActivity(data.days);
    final byCategory = totalsByCategory(data.days);
    final streak = currentStreak(data.days, now);
    final longest = longestStreak(data.days);
    final activeDays = data.days.values.where((d) => d.seconds > 0).length;
    final accuracy = total.answered == 0
        ? null
        : (total.correct * 100 / total.answered).round();
    final maxCategorySeconds = byCategory.values.fold<int>(
      0,
      (best, c) => math.max(best, c.seconds),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.page,
            16,
            AppSpace.page,
            32,
          ),
          children: [
            Text('Statistik', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 16),
            _TileGrid(
              tiles: [
                _Tile(
                  icon: Icons.schedule_rounded,
                  color: theme.colorScheme.primary,
                  value: formatDuration(total.seconds),
                  label: 'Lernzeit gesamt',
                ),
                _Tile(
                  icon: Icons.local_fire_department_rounded,
                  color: AppColors.flame,
                  value: '$streak ${streak == 1 ? 'Tag' : 'Tage'}',
                  label: 'Aktuelle Streak',
                ),
                _Tile(
                  icon: Icons.emoji_events_rounded,
                  color: AppColors.learning,
                  value: '$longest ${longest == 1 ? 'Tag' : 'Tage'}',
                  label: 'Längste Streak',
                ),
                _Tile(
                  icon: Icons.quiz_rounded,
                  color: AppColors.subject(context, 'algorithmen'),
                  value: '${total.answered}',
                  label: 'Antworten',
                ),
                _Tile(
                  icon: Icons.track_changes_rounded,
                  color: AppColors.successOf(context),
                  value: accuracy == null ? '–' : '$accuracy %',
                  label: 'Trefferquote',
                ),
                _Tile(
                  icon: Icons.calendar_month_rounded,
                  color: AppColors.subject(context, 'wiso'),
                  value: '$activeDays',
                  label: activeDays == 1 ? 'Lerntag' : 'Lerntage',
                ),
              ],
            ),
            const SectionTitle('Letzte 7 Tage'),
            AppCard(
              child: _WeekChart(days: data.days, now: now),
            ),
            const SectionTitle('Lernzeit nach Kategorie'),
            for (final subject in content.subjects)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            subjectIcon(subject.id),
                            size: 20,
                            color: AppColors.subject(context, subject.id),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              subject.short,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            formatDuration(
                              subject.categories.fold<int>(
                                0,
                                (sum, c) =>
                                    sum + (byCategory[c.key]?.seconds ?? 0),
                              ),
                            ),
                            style: theme.textTheme.titleSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      for (final category in subject.categories)
                        _CategoryRow(
                          title: category.title,
                          icon: categoryIcon(category.icon),
                          color: AppColors.subject(context, subject.id),
                          activity:
                              byCategory[category.key] ??
                              const CategoryActivity(),
                          maxSeconds: maxCategorySeconds,
                        ),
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

class _Tile {
  const _Tile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });
  final IconData icon;
  final Color color;
  final String value;
  final String label;
}

class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.tiles});
  final List<_Tile> tiles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final columns = constraints.maxWidth >= 560 ? 3 : 2;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final tile in tiles)
              SizedBox(
                width: width,
                child: AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(tile.icon, color: tile.color, size: 24),
                      const SizedBox(height: 12),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          tile.value,
                          style: theme.textTheme.headlineMedium,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(tile.label, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Lernzeit der letzten sieben Tage als Säulen mit Ziellinie bei fünf
/// Minuten. Tage mit erreichtem Tagesziel sind kräftig gefüllt, angefangene
/// Tage blass, heute ist hervorgehoben.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days, required this.now});
  final Map<String, DayActivity> days;
  final DateTime now;

  static const _weekdays = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
  static const _chartHeight = 132.0;
  static const _labelHeight = 20.0;

  /// Breite des Randstreifens für die Beschriftung der Ziellinie.
  static const _gutter = 44.0;

  static String _minutes(int seconds) {
    if (seconds == 0) return '';
    if (seconds < 60) return '<1';
    return '${seconds ~/ 60}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final week = [
      for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i),
    ];
    final seconds = [for (final d in week) days[dayKey(d)]?.seconds ?? 0];
    final total = seconds.fold<int>(0, (a, b) => a + b);
    final reached = seconds.where((s) => s >= streakGoalSeconds).length;
    // Die Ziellinie liegt nie höher als auf 60 % der Diagrammhöhe.
    final top = math.max(
      streakGoalSeconds / 0.6,
      seconds.reduce(math.max) * 1.08,
    );
    final goalY = _chartHeight * streakGoalSeconds / top;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatDuration(total),
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'in den letzten 7 Tagen',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Pill(
              label: '$reached von 7 Tagen',
              color: reached > 0 ? AppColors.flame : muted,
              icon: Icons.local_fire_department_rounded,
            ),
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: _chartHeight + _labelHeight,
          child: Stack(
            children: [
              // Die Ziellinie endet vor ihrer Beschriftung, die in einem
              // eigenen Randstreifen rechts neben den Säulen steht.
              Positioned(
                left: 0,
                right: _gutter,
                bottom: goalY - 0.75,
                child: CustomPaint(
                  painter: _DashedLinePainter(muted.withValues(alpha: 0.45)),
                  size: const Size(double.infinity, 1.5),
                ),
              ),
              Positioned(
                right: 0,
                bottom: goalY - 7,
                child: Text(
                  '5 min',
                  style: theme.textTheme.labelSmall!.copyWith(fontSize: 11),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: _gutter),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Semantics(
                          label:
                              '${_weekdays[week[i].weekday - 1]}: ${formatDuration(seconds[i])}',
                          child: _Bar(
                            share: seconds[i] / top,
                            label: _minutes(seconds[i]),
                            reached: seconds[i] >= streakGoalSeconds,
                            empty: seconds[i] == 0,
                            maxHeight: _chartHeight,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(right: _gutter),
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: i == 6
                            ? theme.colorScheme.primary.withValues(alpha: 0.14)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _weekdays[week[i].weekday - 1],
                        style: theme.textTheme.labelSmall!.copyWith(
                          color: i == 6 ? theme.colorScheme.primary : muted,
                          fontWeight: i == 6
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            _LegendDot(color: AppColors.flame, label: 'Tagesziel erreicht'),
            _LegendDot(
              color: AppColors.flame.withValues(alpha: 0.35),
              label: 'Unter 5 Minuten',
            ),
            Text('Zahlen: Minuten pro Tag', style: theme.textTheme.labelSmall),
          ],
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.share,
    required this.label,
    required this.reached,
    required this.empty,
    required this.maxHeight,
  });

  final double share;
  final String label;
  final bool reached;
  final bool empty;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: share),
      duration: AppMotion.slow,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall!.copyWith(
              color: reached ? AppColors.flame : null,
              fontWeight: reached ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 22,
            height: empty ? 6 : math.max(10, maxHeight * value),
            decoration: BoxDecoration(
              color: empty
                  ? theme.colorScheme.outlineVariant
                  : reached
                  ? AppColors.flame
                  : AppColors.flame.withValues(alpha: 0.35),
              borderRadius: BorderRadius.vertical(
                top: const Radius.circular(5),
                bottom: Radius.circular(empty ? 5 : 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: Theme.of(context).textTheme.labelSmall),
    ],
  );
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height
      ..strokeCap = StrokeCap.round;
    const dash = 5.0;
    const gap = 5.0;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += dash + gap) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dash, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => old.color != color;
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.title,
    required this.icon,
    required this.color,
    required this.activity,
    required this.maxSeconds,
  });

  final String title;
  final IconData icon;
  final Color color;
  final CategoryActivity activity;
  final int maxSeconds;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accuracy = activity.answered == 0
        ? 'noch nicht gelernt'
        : '${(activity.correct * 100 / activity.answered).round()} % richtig';
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
              Text(
                formatDuration(activity.seconds),
                style: theme.textTheme.labelMedium,
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(
                begin: 0,
                end: maxSeconds == 0 ? 0 : activity.seconds / maxSeconds,
              ),
              duration: AppMotion.slow,
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 6,
                color: color,
                backgroundColor: theme.colorScheme.outlineVariant,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(accuracy, style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }
}
