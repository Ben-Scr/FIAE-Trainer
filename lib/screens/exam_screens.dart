import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/session.dart';
import '../logic/stats.dart';
import '../models/app_data.dart';
import '../models/content.dart';
import '../services/sound_service.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/question_widgets.dart';
import 'study_screen.dart' show ReviewTile;

class ExamConfig {
  const ExamConfig({
    required this.subjectId,
    required this.count,
    required this.title,
  });
  final String? subjectId;
  final int count;
  final String title;

  /// Eine Minute pro Frage.
  int get limitSeconds => count * 60;
}

/// Auswahl einer Testprüfung und Verlauf der bisherigen Ergebnisse.
class ExamSetupScreen extends ConsumerStatefulWidget {
  const ExamSetupScreen({super.key});

  @override
  ConsumerState<ExamSetupScreen> createState() => _ExamSetupScreenState();
}

class _ExamSetupScreenState extends ConsumerState<ExamSetupScreen> {
  String? _subjectId;
  int _count = 10;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = ref.watch(contentProvider);
    final exams = ref.watch(appStoreProvider.select((d) => d.exams));
    final available = _subjectId == null
        ? content.allQuestions.length
        : content.subject(_subjectId!).questions.length;
    final count = math.min(_count, available);
    final title = _subjectId == null
        ? 'Alle Fächer'
        : content.subject(_subjectId!).short;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Zurück',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Testprüfung'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.page, 4, AppSpace.page, 32),
        children: [
          Text('Fach', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Choice(
                label: 'Alle Fächer',
                selected: _subjectId == null,
                onTap: () => setState(() => _subjectId = null),
              ),
              for (final s in content.subjects)
                _Choice(
                  label: s.short,
                  selected: _subjectId == s.id,
                  color: AppColors.subject(context, s.id),
                  onTap: () => setState(() => _subjectId = s.id),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Text('Umfang', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final n in const [5, 10, 20])
                _Choice(
                  label: '$n Fragen',
                  selected: _count == n,
                  onTap: () => setState(() => _count = n),
                ),
            ],
          ),
          const SizedBox(height: 22),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Rule(
                  Icons.quiz_rounded,
                  '$count Fragen aus allen Kategorien${count < _count ? ' (mehr gibt es in diesem Fach noch nicht)' : ''}',
                ),
                _Rule(Icons.timer_rounded, '$count Minuten Zeit'),
                const _Rule(
                  Icons.visibility_off_rounded,
                  'Keine Auflösung während der Prüfung',
                ),
                const _Rule(
                  Icons.grading_rounded,
                  'Note nach dem IHK-Schlüssel, bestanden ab 50 %',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Prüfung starten',
            icon: Icons.play_arrow_rounded,
            onPressed: () => context.push(
              '/exam/run',
              extra: ExamConfig(
                subjectId: _subjectId,
                count: count,
                title: title,
              ),
            ),
          ),
          if (exams.isNotEmpty) ...[
            SectionTitle(
              'Letzte Ergebnisse',
              trailing: Pressable(
                onTap: () => context.push('/exam/history'),
                child: Text(
                  'Verlauf ansehen',
                  style: theme.textTheme.labelMedium!.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            for (final exam in exams.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ExamHistoryTile(exam: exam),
              ),
          ],
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? theme.colorScheme.primary;
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.quick,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.13)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? accent : theme.colorScheme.outlineVariant,
            width: selected ? 2 : 1.5,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium!.copyWith(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected ? accent : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

Color _gradeColor(BuildContext context, Grade grade) =>
    grade.passed ? AppColors.successOf(context) : AppColors.errorOf(context);

String _formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

class ExamHistoryTile extends StatelessWidget {
  const ExamHistoryTile({super.key, required this.exam});
  final ExamRecord exam;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grade = Grade.fromPercent(exam.percent);
    final color = _gradeColor(context, grade);
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push('/exam/result/${exam.id}'),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '${grade.value}',
              style: theme.textTheme.titleLarge!.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${exam.title} · ${exam.percent} %',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  '${_formatDate(exam.finishedAt)} · ${exam.correctCount} von ${exam.total} richtig',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

/// Laufende Testprüfung: keine Rückmeldung, freies Blättern, Markieren und
/// Abgabe am Ende oder automatisch bei Ablauf der Zeit.
class ExamRunScreen extends ConsumerStatefulWidget {
  const ExamRunScreen({super.key, required this.config});
  final ExamConfig config;

  @override
  ConsumerState<ExamRunScreen> createState() => _ExamRunScreenState();
}

class _ExamRunScreenState extends ConsumerState<ExamRunScreen> {
  late final List<Question> _questions;
  late final List<List<int>> _orders;

  /// Antworten je Frage. Ein Eintrag fehlt, solange die Antwort nicht
  /// vollständig ist.
  final Map<int, List<int>> _answers = {};

  /// Angefangene, noch unvollständige Eingaben (etwa halbe Zuordnungen).
  final Map<int, List<int>> _drafts = {};
  final Set<int> _flagged = {};
  final _stopwatch = Stopwatch();
  Timer? _ticker;
  int _index = 0;
  bool _submitted = false;

  int get _remaining =>
      math.max(0, widget.config.limitSeconds - _stopwatch.elapsed.inSeconds);

  @override
  void initState() {
    super.initState();
    final random = math.Random();
    _questions = buildExam(
      content: ref.read(contentProvider),
      subjectId: widget.config.subjectId,
      count: widget.config.count,
      random: random,
    );
    _orders = [for (final q in _questions) shuffledOrder(q, random)];
    _stopwatch.start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remaining == 0) {
        _submit();
      } else {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _setAnswer(List<int> value) {
    final q = _questions[_index];
    if (q.isChoice) {
      ref.read(appStoreProvider.notifier).playSound(UiSound.select);
    }
    setState(() {
      _drafts[_index] = value;
      if (q.isComplete(value)) {
        _answers[_index] = value;
      } else {
        _answers.remove(_index);
      }
    });
  }

  void _submit() {
    if (_submitted) return;
    _submitted = true;
    _ticker?.cancel();
    _stopwatch.stop();
    final now = ref.read(clockProvider)();
    final record = ExamRecord(
      id: now.millisecondsSinceEpoch.toString(),
      title: widget.config.title,
      finishedAt: now,
      durationSeconds: math.min(
        _stopwatch.elapsed.inSeconds,
        widget.config.limitSeconds,
      ),
      limitSeconds: widget.config.limitSeconds,
      answers: [
        for (var i = 0; i < _questions.length; i++)
          ExamAnswer(
            questionId: _questions[i].id,
            // Nur bei Auswahlfragen ist die Reihenfolge ohne Bedeutung.
            selected: _questions[i].isChoice
                ? (List.of(_answers[i] ?? const <int>[])..sort())
                : (_answers[i] ?? const []),
            correct: _questions[i].isCorrect(_answers[i] ?? const []),
          ),
      ],
    );
    ref.read(appStoreProvider.notifier)
      ..saveExam(record)
      ..playSound(UiSound.complete);
    context.pushReplacement('/exam/result/${record.id}');
  }

  Future<void> _confirmSubmit() async {
    final open = _questions.length - _answers.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Prüfung abgeben?'),
        content: Text(
          open == 0
              ? 'Du hast alle Fragen beantwortet. Nach der Abgabe kannst du nichts mehr ändern.'
              : open == 1
              ? 'Eine Frage ist noch offen und zählt als falsch.'
              : '$open Fragen sind noch offen und zählen als falsch.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Weiter bearbeiten'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Abgeben'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) _submit();
  }

  Future<void> _confirmCancel() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Prüfung abbrechen?'),
        content: const Text(
          'Deine Antworten werden verworfen und es gibt kein Ergebnis.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Weiter bearbeiten'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Abbrechen',
              style: TextStyle(color: AppColors.errorOf(context)),
            ),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      _submitted = true;
      context.pop();
    }
  }

  void _showOverview() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.page,
              0,
              AppSpace.page,
              20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Übersicht', style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  '${_answers.length} von ${_questions.length} beantwortet · ${_flagged.length} markiert',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (var i = 0; i < _questions.length; i++)
                      _OverviewCell(
                        number: i + 1,
                        answered: _answers.containsKey(i),
                        flagged: _flagged.contains(i),
                        current: i == _index,
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          setState(() => _index = i);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Testprüfung')),
        body: const Center(
          child: Text('Für diese Auswahl gibt es noch keine Fragen.'),
        ),
      );
    }
    final q = _questions[_index];
    final order = _orders[_index];
    final answer = _drafts[_index] ?? q.initialAnswer(order);
    final flagged = _flagged.contains(_index);
    final remaining = _remaining;
    final urgent = remaining <= 60;
    final last = _index == _questions.length - 1;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_submitted) _confirmCancel();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Prüfung abbrechen',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: _confirmCancel,
                    ),
                    Expanded(
                      child: Text(
                        'Frage ${_index + 1} von ${_questions.length}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedContainer(
                      duration: AppMotion.quick,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (urgent
                                    ? AppColors.errorOf(context)
                                    : theme.colorScheme.primary)
                                .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.timer_rounded,
                            size: 17,
                            color: urgent
                                ? AppColors.errorOf(context)
                                : theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            formatClock(remaining),
                            style: theme.textTheme.labelMedium!.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: urgent
                                  ? AppColors.errorOf(context)
                                  : theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Übersicht aller Fragen',
                      icon: const Icon(Icons.grid_view_rounded),
                      onPressed: _showOverview,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  key: ValueKey(_index),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.page,
                    12,
                    AppSpace.page,
                    24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Pill(
                                label: ref
                                    .read(contentProvider)
                                    .subject(q.subjectId)
                                    .short,
                                color: AppColors.subject(context, q.subjectId),
                                icon: subjectIcon(q.subjectId),
                              ),
                            ),
                          ),
                          Pressable(
                            semanticLabel: flagged
                                ? 'Markierung entfernen'
                                : 'Frage markieren',
                            onTap: () => setState(() {
                              if (!_flagged.remove(_index)) {
                                _flagged.add(_index);
                              }
                            }),
                            child: Pill(
                              label: flagged ? 'Markiert' : 'Markieren',
                              color: flagged
                                  ? AppColors.learning
                                  : theme.colorScheme.onSurfaceVariant,
                              icon: flagged
                                  ? Icons.flag_rounded
                                  : Icons.outlined_flag_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      QuestionText(q),
                      const SizedBox(height: 20),
                      AnswerInput(
                        key: ValueKey(_index),
                        question: q,
                        order: order,
                        answer: answer,
                        resolved: false,
                        onChanged: _setAnswer,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.page,
                  8,
                  AppSpace.page,
                  16,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Zurück',
                        kind: ButtonKind.outline,
                        onPressed: _index == 0
                            ? null
                            : () => setState(() => _index--),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: last
                          ? AppButton(
                              label: 'Abgeben',
                              icon: Icons.check_rounded,
                              onPressed: _confirmSubmit,
                            )
                          : AppButton(
                              label: 'Weiter',
                              icon: Icons.arrow_forward_rounded,
                              kind: ButtonKind.tonal,
                              onPressed: () => setState(() => _index++),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverviewCell extends StatelessWidget {
  const _OverviewCell({
    required this.number,
    required this.answered,
    required this.flagged,
    required this.current,
    required this.onTap,
  });

  final int number;
  final bool answered;
  final bool flagged;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Pressable(
      onTap: onTap,
      semanticLabel:
          'Frage $number, ${answered ? 'beantwortet' : 'offen'}${flagged ? ', markiert' : ''}',
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: answered
                  ? primary.withValues(alpha: 0.14)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: current ? primary : theme.colorScheme.outlineVariant,
                width: current ? 2 : 1.5,
              ),
            ),
            child: Text(
              '$number',
              style: theme.textTheme.titleSmall!.copyWith(
                color: answered ? primary : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (flagged)
            const Positioned(
              right: -4,
              top: -6,
              child: Icon(
                Icons.flag_rounded,
                size: 18,
                color: AppColors.learning,
              ),
            ),
        ],
      ),
    );
  }
}

/// Auswertung einer Testprüfung mit Note, Ergebnis je Kategorie und allen
/// Fragen zum Durchgehen.
class ExamResultScreen extends ConsumerStatefulWidget {
  const ExamResultScreen({super.key, required this.examId});
  final String examId;

  @override
  ConsumerState<ExamResultScreen> createState() => _ExamResultScreenState();
}

class _ExamResultScreenState extends ConsumerState<ExamResultScreen> {
  bool _onlyWrong = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = ref.watch(contentProvider);
    final exams = ref.watch(appStoreProvider.select((d) => d.exams));
    final exam = exams.where((e) => e.id == widget.examId).firstOrNull;

    if (exam == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ergebnis')),
        body: const Center(child: Text('Dieses Ergebnis gibt es nicht mehr.')),
      );
    }

    final grade = Grade.fromPercent(exam.percent);
    final color = _gradeColor(context, grade);

    // Ergebnis je Kategorie: (richtig, gesamt).
    final perCategory = <String, (int, int)>{};
    for (final a in exam.answers) {
      final q = content.question(a.questionId);
      if (q == null) continue;
      final (right, total) = perCategory[q.categoryKey] ?? (0, 0);
      perCategory[q.categoryKey] = (right + (a.correct ? 1 : 0), total + 1);
    }

    final shown = [
      for (var i = 0; i < exam.answers.length; i++)
        if (!_onlyWrong || !exam.answers[i].correct) i,
    ];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Schließen',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(exam.title),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.page, 8, AppSpace.page, 32),
        children: [
          AppCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                ProgressRing(
                  value: exam.percent / 100,
                  color: color,
                  size: 150,
                  stroke: 13,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${grade.value}',
                        style: theme.textTheme.displaySmall!.copyWith(
                          fontSize: 46,
                          color: color,
                        ),
                      ),
                      Text('Note', style: theme.textTheme.labelSmall),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  grade.passed ? 'Bestanden' : 'Nicht bestanden',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${exam.percent} % · ${grade.label}',
                  style: theme.textTheme.titleMedium!.copyWith(color: color),
                ),
                const SizedBox(height: 10),
                Text(
                  '${exam.correctCount} von ${exam.total} richtig · ${formatClock(exam.durationSeconds)} von ${formatClock(exam.limitSeconds)} Minuten',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SectionTitle('Nach Kategorie'),
          AppCard(
            child: Column(
              children: [
                for (final entry in perCategory.entries)
                  _CategoryResult(
                    category: content.category(entry.key),
                    right: entry.value.$1,
                    total: entry.value.$2,
                  ),
              ],
            ),
          ),
          SectionTitle(
            'Alle Fragen',
            trailing: _Choice(
              label: 'Nur falsche',
              selected: _onlyWrong,
              onTap: () => setState(() => _onlyWrong = !_onlyWrong),
            ),
          ),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Keine falschen Antworten. Stark!',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          for (final i in shown)
            if (content.question(exam.answers[i].questionId) case final q?)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ReviewTile(
                  key: ValueKey(q.id),
                  question: q,
                  answer: exam.answers[i].selected,
                  correct: exam.answers[i].correct,
                  number: i + 1,
                ),
              ),
        ],
      ),
    );
  }
}

class _CategoryResult extends StatelessWidget {
  const _CategoryResult({
    required this.category,
    required this.right,
    required this.total,
  });
  final Category? category;
  final int right;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category = this.category;
    if (category == null) return const SizedBox.shrink();
    final color = AppColors.subject(context, category.subjectId);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(categoryIcon(category.icon), size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(category.title, style: theme.textTheme.titleSmall),
          ),
          SizedBox(
            width: 70,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : right / total,
                minHeight: 6,
                color: color,
                backgroundColor: theme.colorScheme.outlineVariant,
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 34,
            child: Text(
              '$right/$total',
              textAlign: TextAlign.right,
              style: theme.textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}
