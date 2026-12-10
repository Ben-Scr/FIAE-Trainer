import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_data.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'exam_screens.dart' show ExamHistoryTile;
import '../l10n/l10n.dart';

/// Prüfungsverlauf: Kennzahlen, Verlauf der Ergebnisse und alle
/// abgegebenen Testprüfungen.
class ExamHistoryScreen extends ConsumerWidget {
  const ExamHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final exams = ref.watch(appStoreProvider.select((d) => d.exams));
    final muted = theme.colorScheme.onSurfaceVariant;

    Widget body;
    if (exams.isEmpty) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.show_chart_rounded, size: 64, color: muted),
              const SizedBox(height: 16),
              Text(
                context.l10n.noExamYet,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.noExamYetBody,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium!.copyWith(color: muted),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: context.l10n.startMockExam,
                icon: Icons.play_arrow_rounded,
                expand: false,
                onPressed: () => context.push('/exam'),
              ),
            ],
          ),
        ),
      );
    } else {
      final percents = [for (final e in exams) e.percent];
      final average = (percents.reduce((a, b) => a + b) / percents.length)
          .round();
      final best = percents.reduce(math.max);
      final passed = percents.where((p) => p >= 50).length;
      // Älteste zuerst, höchstens die letzten 12.
      final recent = exams.take(12).toList().reversed.toList();

      body = ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.page, 4, AppSpace.page, 32),
        children: [
          AppCard(
            child: Row(
              children: [
                _Figure('${exams.length}', context.l10n.exams),
                _Figure(
                  context.l10n.percent(value: average),
                  context.l10n.average,
                ),
                _Figure(context.l10n.percent(value: best), context.l10n.best),
                _Figure('$passed', context.l10n.passedLower),
              ],
            ),
          ),
          if (recent.length >= 2) ...[
            SectionTitle(context.l10n.history),
            AppCard(
              padding: const EdgeInsets.fromLTRB(14, 18, 18, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 170,
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _TrendPainter(
                        values: [for (final e in recent) e.percent],
                        line: theme.colorScheme.primary,
                        grid: theme.colorScheme.outlineVariant,
                        pass: AppColors.successOf(context),
                        fail: AppColors.errorOf(context),
                        surface: theme.colorScheme.surface,
                        label: theme.textTheme.labelSmall!,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(left: 30),
                    child: Text(
                      recent.length == exams.length
                          ? context.l10n.historyAllExams(n: recent.length)
                          : context.l10n.historyRecentExams(n: recent.length),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
          SectionTitle(context.l10n.allResults),
          for (final exam in exams)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Dismissible(
                key: ValueKey(exam.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: AppColors.errorOf(context).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppSpace.radius),
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.errorOf(context),
                  ),
                ),
                confirmDismiss: (_) => _confirmDelete(context, exam),
                onDismissed: (_) =>
                    ref.read(appStoreProvider.notifier).deleteExam(exam.id),
                child: ExamHistoryTile(exam: exam),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              context.l10n.swipeToDelete,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.back,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(context.l10n.examHistory),
      ),
      body: body,
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, ExamRecord exam) =>
      showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.deleteResultTitle),
          content: Text(
            context.l10n.deleteResultBody(
              title: exam.title,
              percent: exam.percent,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                context.l10n.delete,
                style: TextStyle(color: AppColors.errorOf(context)),
              ),
            ),
          ],
        ),
      );
}

class _Figure extends StatelessWidget {
  const _Figure(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: theme.textTheme.labelSmall),
          ),
        ],
      ),
    );
  }
}

/// Linie der Ergebnisse in Prozent mit Hilfslinien bei 0, 50 und 100.
class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.values,
    required this.line,
    required this.grid,
    required this.pass,
    required this.fail,
    required this.surface,
    required this.label,
  });

  final List<int> values;
  final Color line;
  final Color grid;
  final Color pass;
  final Color fail;
  final Color surface;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    const gutter = 30.0;
    const pad = 8.0;
    final left = gutter;
    final right = size.width - pad;
    final top = pad;
    final bottom = size.height - pad;
    double y(num percent) => bottom - (bottom - top) * percent / 100;
    double x(int i) => values.length == 1
        ? (left + right) / 2
        : left + pad + (right - left - 2 * pad) * i / (values.length - 1);

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final mark in const [0, 50, 100]) {
      final yy = y(mark);
      if (mark == 50) {
        // Bestehensgrenze gestrichelt.
        final dash = Paint()
          ..color = pass.withValues(alpha: 0.7)
          ..strokeWidth = 1.2;
        for (var dx = left; dx < right; dx += 8) {
          canvas.drawLine(
            Offset(dx, yy),
            Offset(math.min(dx + 4, right), yy),
            dash,
          );
        }
      } else {
        canvas.drawLine(Offset(left, yy), Offset(right, yy), gridPaint);
      }
      final text = TextPainter(
        text: TextSpan(text: '$mark', style: label),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(left - 8 - text.width, yy - text.height / 2));
    }

    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final point = Offset(x(i), y(values[i]));
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    for (var i = 0; i < values.length; i++) {
      final point = Offset(x(i), y(values[i]));
      canvas.drawCircle(point, 5.5, Paint()..color = surface);
      canvas.drawCircle(
        point,
        4,
        Paint()..color = values[i] >= 50 ? pass : fail,
      );
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.values.length != values.length ||
      old.line != line ||
      old.surface != surface ||
      !_same(old.values, values);

  static bool _same(List<int> a, List<int> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
