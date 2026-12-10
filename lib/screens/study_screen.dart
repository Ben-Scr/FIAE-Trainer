import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/fsrs.dart';
import '../logic/session.dart';
import '../logic/stats.dart';
import '../models/app_data.dart';
import '../models/content.dart';
import '../services/sound_service.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/question_widgets.dart';
import '../widgets/streak_celebration.dart';

class _Item {
  _Item(this.question, {this.repeat = false});
  final Question question;

  /// Wiederholung einer in dieser Sitzung falsch beantworteten Frage.
  final bool repeat;
}

/// Lernsitzung: eine Frage pro Bildschirm, nach der Antwort folgen Auflösung
/// und Erklärung. Falsch beantwortete Fragen kommen in derselben Sitzung
/// noch einmal.
class StudyScreen extends ConsumerStatefulWidget {
  const StudyScreen({super.key, required this.scope});
  final Scope scope;

  @override
  ConsumerState<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends ConsumerState<StudyScreen>
    with WidgetsBindingObserver {
  /// Nach so vielen anderen Fragen kommt eine falsch beantwortete wieder.
  static const _repeatGap = 4;
  static const _maxRepeats = 2;

  final _scroll = ScrollController();
  final _random = math.Random();
  late final QuestionTimer _timer;

  List<_Item> _queue = [];
  int _index = 0;
  List<int> _order = [];
  List<int> _answer = const [];
  bool _checked = false;
  bool _unsure = false;
  CardState? _previousCard;
  bool _finished = false;

  final Map<String, bool> _firstTry = {};
  final Map<String, int> _repeats = {};
  final List<Question> _wrong = [];
  int _sessionSeconds = 0;
  bool _goalReachedAtStart = false;

  _Item get _item => _queue[_index];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = QuestionTimer(clock: ref.read(clockProvider));
    _startSession();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Im Hintergrund läuft keine Lernzeit.
    if (state == AppLifecycleState.resumed) {
      _timer.resume();
    } else {
      _timer.pause();
    }
  }

  void _startSession() {
    final data = ref.read(appStoreProvider);
    final now = ref.read(clockProvider)();
    final questions = buildSession(
      content: ref.read(contentProvider),
      data: data,
      scope: widget.scope,
      now: now,
      random: _random,
    );
    _queue = [for (final q in questions) _Item(q)];
    _index = 0;
    _finished = false;
    _firstTry.clear();
    _repeats.clear();
    _wrong.clear();
    _sessionSeconds = 0;
    _goalReachedAtStart =
        (data.days[dayKey(now)]?.seconds ?? 0) >= streakGoalSeconds;
    if (_queue.isNotEmpty) _showQuestion();
  }

  void _showQuestion() {
    final q = _item.question;
    _order = shuffledOrder(q, _random);
    _answer = q.initialAnswer(_order);
    _checked = false;
    _unsure = false;
    _previousCard = null;
    _timer.start();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _check() {
    final item = _item;
    final q = item.question;
    final correct = q.isCorrect(_answer);
    final seconds = _timer.takeSeconds();
    _previousCard = ref.read(appStoreProvider).cards[q.id];

    ref
        .read(appStoreProvider.notifier)
        .recordAnswer(
          q,
          correct: correct,
          seconds: seconds,
          rating: item.repeat ? null : (correct ? Rating.good : Rating.again),
        );
    if (correct) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
    ref
        .read(appStoreProvider.notifier)
        .playSound(correct ? UiSound.correct : UiSound.wrong);

    setState(() {
      _checked = true;
      _sessionSeconds += seconds;
      if (!item.repeat) {
        _firstTry[q.id] = correct;
        if (!correct) _wrong.add(q);
      }
      final repeats = _repeats[q.id] ?? 0;
      if (!correct && repeats < _maxRepeats) {
        _repeats[q.id] = repeats + 1;
        final position = math.min(_index + 1 + _repeatGap, _queue.length);
        _queue.insert(position, _Item(q, repeat: true));
      }
    });

    // Die Erklärung ins Bild holen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        math.min(_scroll.position.maxScrollExtent, _scroll.offset + 260),
        duration: AppMotion.medium,
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _toggleUnsure() {
    setState(() => _unsure = !_unsure);
    ref
        .read(appStoreProvider.notifier)
        .rerate(
          _item.question,
          _previousCard,
          _unsure ? Rating.hard : Rating.good,
        );
  }

  void _next() {
    final reading = _timer.takeSeconds();
    ref.read(appStoreProvider.notifier).addStudyTime(_item.question, reading);
    setState(() {
      _sessionSeconds += reading;
      if (_index + 1 >= _queue.length) {
        _finished = true;
        ref.read(appStoreProvider.notifier).playSound(UiSound.complete);
      } else {
        _index++;
        _showQuestion();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider);
    final title = widget.scope.title(content);

    if (_queue.isEmpty) {
      return _EmptySession(title: title, mistakes: widget.scope.mistakesOnly);
    }
    if (_finished) {
      return _Summary(
        title: title,
        firstTry: _firstTry,
        wrong: _wrong,
        sessionSeconds: _sessionSeconds,
        goalReachedAtStart: _goalReachedAtStart,
        onAgain: () => setState(_startSession),
      );
    }

    final theme = Theme.of(context);
    final item = _item;
    final q = item.question;
    final color = AppColors.subject(context, q.subjectId);
    final subject = content.subject(q.subjectId);
    final topic = content.topicOf(q);
    final progress = (_index + (_checked ? 1 : 0)) / _queue.length;
    final correct = _checked && q.isCorrect(_answer);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, AppSpace.page, 4),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Sitzung beenden',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => context.pop(),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: progress),
                        duration: AppMotion.medium,
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => LinearProgressIndicator(
                          value: value,
                          minHeight: 8,
                          color: color,
                          backgroundColor: theme.colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_index + 1}/${_queue.length}',
                    style: theme.textTheme.labelMedium!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppMotion.medium,
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0.06, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                layoutBuilder: (current, previous) =>
                    current ?? const SizedBox(),
                child: SingleChildScrollView(
                  key: ValueKey(_index),
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.page,
                    12,
                    AppSpace.page,
                    24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Pill(
                            label: '${subject.short} · ${topic.title}',
                            color: color,
                            icon: subjectIcon(subject.id),
                          ),
                          if (item.repeat)
                            Pill(
                              label: 'Wiederholung',
                              color: AppColors.learning,
                              icon: Icons.replay_rounded,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      QuestionText(q),
                      const SizedBox(height: 20),
                      AnswerInput(
                        // Eigener Zustand je Frage, auch bei Wiederholungen.
                        key: ValueKey(_index),
                        question: q,
                        order: _order,
                        answer: _answer,
                        resolved: _checked,
                        onChanged: (value) {
                          if (q.isChoice) {
                            ref
                                .read(appStoreProvider.notifier)
                                .playSound(UiSound.select);
                          }
                          setState(() => _answer = value);
                        },
                      ),
                      AnimatedSize(
                        duration: AppMotion.medium,
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: !_checked
                            ? const SizedBox(width: double.infinity)
                            : Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ExplanationPanel(
                                      question: q,
                                      answer: _answer,
                                    ),
                                    if (correct && !item.repeat)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 10),
                                        child: _UnsureToggle(
                                          active: _unsure,
                                          onTap: _toggleUnsure,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                      ),
                    ],
                  ),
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
              child: _checked
                  ? AppButton(
                      label: _index + 1 >= _queue.length
                          ? 'Auswertung'
                          : 'Weiter',
                      icon: Icons.arrow_forward_rounded,
                      color: correct ? AppColors.successOf(context) : null,
                      onPressed: _next,
                    )
                  : AppButton(
                      label: 'Prüfen',
                      onPressed: q.isComplete(_answer) ? _check : null,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Umschalter „War unsicher“. Die Frage kommt dann früher wieder.
class _UnsureToggle extends StatelessWidget {
  const _UnsureToggle({required this.active, required this.onTap});
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = active
        ? AppColors.learning
        : theme.colorScheme.onSurfaceVariant;
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.quick,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active
              ? AppColors.learning.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: active
                ? AppColors.learning
                : theme.colorScheme.outlineVariant,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active ? Icons.check_rounded : Icons.help_outline_rounded,
              size: 18,
              color: color,
            ),
            const SizedBox(width: 6),
            Text(
              active ? 'Kommt früher wieder' : 'War unsicher',
              style: theme.textTheme.labelMedium!.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySession extends StatelessWidget {
  const _EmptySession({required this.title, required this.mistakes});
  final String title;

  /// Ob die Sitzung aus der Fehlerliste kam.
  final bool mistakes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Zurück',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.task_alt_rounded,
                size: 64,
                color: AppColors.successOf(context),
              ),
              const SizedBox(height: 16),
              Text(
                mistakes
                    ? 'Fehlerliste abgearbeitet'
                    : 'Für heute ist alles wiederholt',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                mistakes ? 'Es sind keine Fehler mehr offen.' : 'Neue Fragen gibt es morgen wieder. Du kannst jederzeit ein Thema gezielt üben.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: mistakes ? 'Fertig' : 'Zu den Themen',
                expand: false,
                onPressed: () =>
                    mistakes ? context.go('/home') : context.go('/topics'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({
    required this.title,
    required this.firstTry,
    required this.wrong,
    required this.sessionSeconds,
    required this.goalReachedAtStart,
    required this.onAgain,
  });

  final String title;
  final Map<String, bool> firstTry;
  final List<Question> wrong;
  final int sessionSeconds;
  final bool goalReachedAtStart;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final data = ref.watch(appStoreProvider);
    final now = ref.watch(clockProvider)();
    final total = firstTry.length;
    final right = firstTry.values.where((v) => v).length;
    final share = total == 0 ? 0.0 : right / total;
    final todaySeconds = data.days[dayKey(now)]?.seconds ?? 0;
    final goalReached = todaySeconds >= streakGoalSeconds;
    final streak = currentStreak(data.days, now);
    final todayLine =
        'Heute gelernt: ${formatClock(todaySeconds)} von 5:00 Minuten';
    final ringColor = share >= 0.5
        ? AppColors.successOf(context)
        : AppColors.learning;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.page,
                  28,
                  AppSpace.page,
                  16,
                ),
                children: [
                  Center(
                    child: ProgressRing(
                      value: share,
                      color: ringColor,
                      size: 148,
                      stroke: 13,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$right/$total',
                            style: theme.textTheme.displaySmall,
                          ),
                          Text('richtig', style: theme.textTheme.labelSmall),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    share == 1
                        ? 'Alles richtig'
                        : share >= 0.5
                        ? 'Gut gemacht'
                        : 'Dranbleiben lohnt sich',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$title · ${formatDuration(sessionSeconds)} gelernt',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppCard(
                    color: goalReached
                        ? AppColors.flame.withValues(alpha: 0.10)
                        : null,
                    borderColor: goalReached ? AppColors.flame : null,
                    // Ist die Streak in dieser Runde gestiegen, wird das
                    // gefeiert. Sonst steht der Stand ruhig da.
                    child: goalReached && !goalReachedAtStart
                        ? StreakCelebration(
                            streak: streak,
                            highlight: streakHighlight(data.days, now),
                            footer: todayLine,
                          )
                        : Row(
                            children: [
                              StreakFlame(
                                active: goalReached,
                                size: 40,
                                streak: streak,
                                alive: true,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      goalReached
                                          ? 'Streak: $streak ${streak == 1 ? 'Tag' : 'Tage'}'
                                          : 'Noch ${formatClock(streakGoalSeconds - todaySeconds)} bis zum Tagesziel',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      todayLine,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                  ),
                  if (wrong.isNotEmpty) ...[
                    const SectionTitle('Zum Nachlesen'),
                    for (final q in wrong)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ReviewTile(question: q),
                      ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.page,
                8,
                AppSpace.page,
                16,
              ),
              child: Column(
                children: [
                  AppButton(label: 'Fertig', onPressed: () => context.pop()),
                  const SizedBox(height: 10),
                  AppButton(
                    label: 'Noch eine Runde',
                    icon: Icons.replay_rounded,
                    kind: ButtonKind.outline,
                    onPressed: onAgain,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Aufklappbare Frage mit richtiger Antwort und Erklärung, für die
/// Nachlese nach einer Sitzung oder Testprüfung.
class ReviewTile extends StatefulWidget {
  const ReviewTile({
    super.key,
    required this.question,
    this.answer = const [],
    this.correct,
    this.number,
    this.onRemove,
  });

  final Question question;

  /// Zeigt einen Knopf, der die Frage aus der Fehlerliste nimmt.
  final VoidCallback? onRemove;

  /// Die gegebene Antwort. Leer, wenn sie nicht gezeigt werden soll.
  final List<int> answer;

  /// Ob die Frage richtig beantwortet wurde. `null` blendet das Symbol aus.
  final bool? correct;
  final int? number;

  @override
  State<ReviewTile> createState() => _ReviewTileState();
}

class _ReviewTileState extends State<ReviewTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = widget.question;
    final verdict = widget.correct;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Pressable(
            scale: 0.99,
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (verdict != null) ...[
                    Icon(
                      verdict
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      color: verdict
                          ? AppColors.successOf(context)
                          : AppColors.errorOf(context),
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      '${widget.number == null ? '' : '${widget.number}. '}${q.text.split('\n').first}',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: AppMotion.quick,
                    child: Icon(
                      Icons.expand_more_rounded,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: AppMotion.medium,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !_open
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.onRemove != null)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: widget.onRemove,
                              icon: const Icon(
                                Icons.playlist_remove_rounded,
                                size: 20,
                              ),
                              label: const Text(
                                'Aus der Fehlerliste entfernen',
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor:
                                    theme.colorScheme.onSurfaceVariant,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        if (q.isChoice)
                          for (var i = 0; i < q.options.length; i++)
                            if (q.correct.contains(i) ||
                                widget.answer.contains(i))
                              _ReviewOption(
                                text: q.options[i],
                                correct: q.correct.contains(i),
                                chosen: widget.answer.contains(i),
                              ),
                        if (!q.isChoice) ...[
                          if (widget.answer.isNotEmpty &&
                              !q.isCorrect(widget.answer))
                            _ReviewLines(
                              label: 'Deine Antwort',
                              lines: q.describe(widget.answer),
                              correct: false,
                            ),
                          _ReviewLines(
                            label: 'Richtige Lösung',
                            lines: q.describe(q.solutionAnswer),
                            correct: true,
                          ),
                        ],
                        const SizedBox(height: 8),
                        ExplanationPanel(
                          question: q,
                          // Die Lösung steht schon darüber, deshalb bekommt
                          // die Erklärung die richtige Antwort, sofern keine
                          // falsche Auswahl mit Hinweis zu zeigen ist.
                          answer: q.isChoice && widget.answer.isNotEmpty
                              ? widget.answer
                              : q.solutionAnswer,
                          showVerdict: false,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Antwort oder Lösung einer Frage ohne Antwortmöglichkeiten, zeilenweise.
class _ReviewLines extends StatelessWidget {
  const _ReviewLines({
    required this.label,
    required this.lines,
    required this.correct,
  });
  final String label;
  final List<String> lines;
  final bool correct;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = correct
        ? AppColors.successOf(context)
        : AppColors.errorOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall!.copyWith(color: color),
          ),
          const SizedBox(height: 2),
          for (final line in lines)
            Text(
              line,
              style: theme.textTheme.bodyMedium!.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }
}

class _ReviewOption extends StatelessWidget {
  const _ReviewOption({
    required this.text,
    required this.correct,
    required this.chosen,
  });
  final String text;
  final bool correct;
  final bool chosen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = correct
        ? AppColors.successOf(context)
        : AppColors.errorOf(context);
    final label = correct
        ? (chosen ? 'Richtig gewählt' : 'Richtige Antwort')
        : 'Deine Antwort';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            correct ? Icons.check_rounded : Icons.close_rounded,
            size: 20,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall!.copyWith(color: color),
                ),
                Text(
                  text,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
