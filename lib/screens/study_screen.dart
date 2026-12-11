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
import '../widgets/question_actions.dart';
import '../widgets/question_widgets.dart';
import '../widgets/rich_content.dart';
import '../widgets/streak_celebration.dart';
import '../l10n/l10n.dart';

class _Item {
  _Item(this.question, {this.repeat = false});
  final Question question;

  /// Wiederholung einer in dieser Sitzung falsch beantworteten Frage.
  final bool repeat;

  // Der Stand der Frage bleibt erhalten, damit man zu ihr zurückblättern
  // kann. Reihenfolge und Antwort entstehen beim ersten Anzeigen.
  List<int> order = const [];
  List<int> answer = const [];
  bool shown = false;
  bool checked = false;
  bool unsure = false;
  CardState? previousCard;

  // Offene Aufgabe: die notierte Antwort und ob die Musterlösung offen liegt.
  String text = '';
  bool revealed = false;
}

/// Lernsitzung: eine Frage pro Bildschirm, nach der Antwort folgen Auflösung
/// und Erklärung. Falsch beantwortete Fragen kommen in derselben Sitzung
/// noch einmal. Man kann zurück- und wieder vorblättern und Fragen
/// überspringen; übersprungene Fragen bleiben unbewertet.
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

  /// Die am weitesten hinten liegende Frage, die schon gezeigt wurde.
  int _furthest = 0;

  /// Ob zuletzt vorwärts geblättert wurde, für die Richtung der Animation.
  bool _forward = true;
  bool _finished = false;

  /// Das Beenden wurde bestätigt, der Bildschirm darf geschlossen werden.
  bool _leaving = false;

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
    _furthest = 0;
    _forward = true;
    _finished = false;
    _firstTry.clear();
    _repeats.clear();
    _wrong.clear();
    _sessionSeconds = 0;
    _goalReachedAtStart = dayGoalReached(data.days[dayKey(now)]);
    if (_queue.isNotEmpty) _showQuestion();
  }

  void _showQuestion() {
    final item = _item;
    if (!item.shown) {
      item.shown = true;
      item.order = shuffledOrder(item.question, _random);
      item.answer = item.question.initialAnswer(item.order);
    }
    _furthest = math.max(_furthest, _index);
    _timer.start();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _check() {
    final correct = _item.question.isCorrect(_item.answer);
    _record(correct: correct, rating: correct ? Rating.good : Rating.again);

    // Die Erklärung ins Bild holen.
    _scrollDown();
  }

  /// Deckt die Musterlösung einer offenen Aufgabe auf.
  void _reveal() {
    final item = _item;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => item.revealed = true);
    _scrollDown();
  }

  /// Verbucht die Selbsteinschätzung einer offenen Aufgabe und geht weiter.
  void _rate(SelfRating rating) {
    _item.answer = [rating.index];
    _record(correct: rating.passed, rating: ratingOf(rating));
    _next();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        math.min(_scroll.position.maxScrollExtent, _scroll.offset + 260),
        duration: AppMotion.medium,
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _record({required bool correct, required Rating rating}) {
    final item = _item;
    final q = item.question;
    final seconds = _timer.takeSeconds(max: maxSecondsFor(q));
    item.previousCard = ref.read(appStoreProvider).cards[q.id];

    ref
        .read(appStoreProvider.notifier)
        .recordAnswer(
          q,
          correct: correct,
          seconds: seconds,
          rating: item.repeat ? null : rating,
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
      item.checked = true;
      _sessionSeconds += seconds;
      if (!item.repeat) {
        _firstTry[q.id] = correct;
        if (!correct) _wrong.add(q);
      }
      final repeats = _repeats[q.id] ?? 0;
      if (!correct && repeats < _maxRepeats) {
        _repeats[q.id] = repeats + 1;
        // Hinter alles schon Gezeigte, auch wenn gerade zurückgeblättert ist.
        final position = math.min(_furthest + 1 + _repeatGap, _queue.length);
        _queue.insert(position, _Item(q, repeat: true));
      }
    });
  }

  void _toggleUnsure() {
    final item = _item;
    setState(() => item.unsure = !item.unsure);
    ref
        .read(appStoreProvider.notifier)
        .rerate(
          item.question,
          item.previousCard,
          item.unsure ? Rating.hard : Rating.good,
        );
  }

  /// Bucht die auf der aktuellen Frage verbrachte Zeit, bevor sie verlassen
  /// wird.
  void _leaveQuestion() {
    final seconds = _timer.takeSeconds(max: maxSecondsFor(_item.question));
    ref.read(appStoreProvider.notifier).addStudyTime(_item.question, seconds);
    _sessionSeconds += seconds;
  }

  /// Geht zur nächsten Frage, auch ohne Antwort (Überspringen). Nach der
  /// letzten Frage folgt die Auswertung.
  void _next() {
    setState(() {
      _leaveQuestion();
      if (_index + 1 >= _queue.length) {
        _finished = true;
        ref.read(appStoreProvider.notifier).playSound(UiSound.complete);
      } else {
        _forward = true;
        _index++;
        _showQuestion();
      }
    });
  }

  void _previous() {
    if (_index == 0) return;
    setState(() {
      _leaveQuestion();
      _forward = false;
      _index--;
      _showQuestion();
    });
  }

  Future<void> _confirmEnd() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.endSessionTitle),
        content: Text(context.l10n.endSessionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.keepStudying),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.endSessionConfirm),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      setState(() => _leaving = true);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider);
    final title = widget.scope.title(content, context.l10n);

    if (_queue.isEmpty) {
      return _EmptySession(title: title, kind: widget.scope.kind);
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
    final checked = item.checked;
    final answered = _queue.where((i) => i.checked).length;
    final progress = answered / _queue.length;
    final correct = checked && q.isCorrect(item.answer);
    final last = _index + 1 >= _queue.length;

    return PopScope(
      canPop: _leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmEnd();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: context.l10n.endSession,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: _confirmEnd,
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: progress),
                          duration: AppMotion.medium,
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) =>
                              LinearProgressIndicator(
                                value: value,
                                minHeight: 8,
                                color: color,
                                backgroundColor:
                                    theme.colorScheme.outlineVariant,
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
                    const SizedBox(width: 4),
                    BookmarkButton(questionId: q.id),
                    QuestionMenuButton(question: q),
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
                        begin: Offset(_forward ? 0.06 : -0.06, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  layoutBuilder: (current, previous) =>
                      current ?? const SizedBox(),
                  child: SingleChildScrollView(
                    key: ObjectKey(item),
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
                                label: context.l10n.repetition,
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
                          key: ObjectKey(item),
                          question: q,
                          order: item.order,
                          answer: item.answer,
                          resolved: checked,
                          onChanged: (value) {
                            if (q.isChoice) {
                              ref
                                  .read(appStoreProvider.notifier)
                                  .playSound(UiSound.select);
                            }
                            setState(() => item.answer = value);
                          },
                        ),
                        if (q.isOpen)
                          OpenAnswerField(
                            key: ValueKey((item, 'text')),
                            text: item.text,
                            readOnly: item.revealed,
                            onChanged: (text) => item.text = text,
                          ),
                        AnimatedSize(
                          duration: AppMotion.medium,
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topCenter,
                          child: q.isOpen
                              ? (!item.revealed
                                    ? const SizedBox(width: double.infinity)
                                    : Padding(
                                        padding: const EdgeInsets.only(top: 14),
                                        child: SolutionPanel(
                                          question: q,
                                          rating: checked
                                              ? SelfRating.of(item.answer)
                                              : null,
                                        ),
                                      ))
                              : !checked
                              ? const SizedBox(width: double.infinity)
                              : Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ExplanationPanel(
                                        question: q,
                                        answer: item.answer,
                                      ),
                                      NoteCard(
                                        question: q,
                                        padding: const EdgeInsets.only(top: 10),
                                      ),
                                      if (correct && !item.repeat)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 10,
                                          ),
                                          child: _UnsureToggle(
                                            active: item.unsure,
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
                child: q.isOpen && item.revealed && !checked
                    ? Column(
                        children: [
                          Text(
                            context.l10n.selfRatingPrompt,
                            style: theme.textTheme.labelMedium!.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SelfRatingBar(
                            options: SelfRating.values,
                            selected: null,
                            onSelected: _rate,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          IconButton(
                            tooltip: context.l10n.previousQuestion,
                            icon: const Icon(Icons.arrow_back_rounded),
                            onPressed: _index == 0 ? null : _previous,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: checked
                                ? AppButton(
                                    label: last
                                        ? context.l10n.summary
                                        : context.l10n.next,
                                    icon: Icons.arrow_forward_rounded,
                                    color: correct
                                        ? AppColors.successOf(context)
                                        : null,
                                    onPressed: _next,
                                  )
                                : q.isOpen
                                ? AppButton(
                                    label: context.l10n.showSolution,
                                    onPressed: _reveal,
                                  )
                                : AppButton(
                                    label: context.l10n.check,
                                    onPressed: q.isComplete(item.answer)
                                        ? _check
                                        : null,
                                  ),
                          ),
                          if (!checked) ...[
                            const SizedBox(width: 4),
                            TextButton(
                              onPressed: _next,
                              child: Text(context.l10n.skip),
                            ),
                          ],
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
              active ? context.l10n.comesBackSooner : context.l10n.wasUnsure,
              style: theme.textTheme.labelMedium!.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySession extends StatelessWidget {
  const _EmptySession({required this.title, required this.kind});
  final String title;

  /// Woher die Sitzung kam: Davon hängt ab, warum sie leer ist.
  final ScopeKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final (
      IconData icon,
      String headline,
      String body,
      String action,
      String target,
    ) = switch (kind) {
      ScopeKind.mistakes => (
        Icons.task_alt_rounded,
        l10n.mistakesCleared,
        l10n.noMistakesLeft,
        l10n.done,
        '/home',
      ),
      ScopeKind.bookmarks => (
        Icons.bookmark_outline_rounded,
        l10n.bookmarksEmptyTitle,
        l10n.bookmarksEmptyBody,
        l10n.toTopics,
        '/topics',
      ),
      ScopeKind.weakest => (
        Icons.insights_rounded,
        l10n.weakTrainingEmptyTitle,
        l10n.weakTrainingEmptyBody,
        l10n.toTopics,
        '/topics',
      ),
      ScopeKind.content => (
        Icons.task_alt_rounded,
        l10n.allReviewedToday,
        l10n.newQuestionsTomorrow,
        l10n.toTopics,
        '/topics',
      ),
    };
    final neutral = kind == ScopeKind.weakest || kind == ScopeKind.bookmarks;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.back,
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
                icon,
                size: 64,
                color: neutral
                    ? theme.colorScheme.primary
                    : AppColors.successOf(context),
              ),
              const SizedBox(height: 16),
              Text(
                headline,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: action,
                expand: false,
                onPressed: () => context.go(target),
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
    final todayAnswers = data.days[dayKey(now)]?.answered ?? 0;
    final goalReached = todayAnswers >= streakGoalAnswers;
    final streak = currentStreak(data.days, now);
    final todayLine = context.l10n.studiedTodayOf(
      n: todayAnswers,
      goal: streakGoalAnswers,
    );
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
                          Text(
                            context.l10n.correctLower,
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    share == 1
                        ? context.l10n.allCorrect
                        : share >= 0.5
                        ? context.l10n.wellDone
                        : context.l10n.keepGoing,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.sessionSummary(
                      title: title,
                      duration: formatDuration(sessionSeconds),
                    ),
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
                            highlight: streakHighlight(
                              data.days,
                              now,
                              context.l10n,
                            ),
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
                                          ? context.l10n.streakLabel(n: streak)
                                          : context.l10n.questionsToGoal(
                                              n:
                                                  streakGoalAnswers -
                                                  todayAnswers,
                                            ),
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
                    SectionTitle(context.l10n.forReview),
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
                  AppButton(
                    label: context.l10n.done,
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(height: 10),
                  AppButton(
                    label: context.l10n.anotherRound,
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
    this.text,
    this.detail,
  });

  final Question question;

  /// Offene Aufgabe: die in der App notierte Antwort.
  final String? text;

  /// Zusatz unter dem Fragetext, etwa die erreichten Punkte.
  final String? detail;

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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.number == null ? '' : '${widget.number}. '}${q.text.split('\n').first}',
                          style: theme.textTheme.titleSmall,
                        ),
                        if (widget.detail != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              widget.detail!,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                      ],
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
                        Row(
                          children: [
                            if (widget.onRemove != null)
                              Flexible(
                                child: TextButton.icon(
                                  onPressed: widget.onRemove,
                                  icon: const Icon(
                                    Icons.playlist_remove_rounded,
                                    size: 20,
                                  ),
                                  label: Text(context.l10n.removeFromMistakes),
                                  style: TextButton.styleFrom(
                                    foregroundColor:
                                        theme.colorScheme.onSurfaceVariant,
                                    padding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                            const Spacer(),
                            BookmarkButton(questionId: q.id),
                            QuestionMenuButton(question: q),
                          ],
                        ),
                        if (q.image != null) ...[
                          QuestionImage(
                            asset: q.image!,
                            label: q.imageAlt ?? '',
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (q.isOpen) ...[
                          if (q.text.contains('\n')) ...[
                            CodeBlock(_restOf(q.text)),
                            const SizedBox(height: 10),
                          ],
                          if (widget.text != null) ...[
                            OwnAnswer(widget.text),
                            const SizedBox(height: 10),
                          ],
                          SolutionPanel(
                            question: q,
                            rating: SelfRating.of(widget.answer),
                          ),
                        ],
                        if (q.isChoice)
                          for (var i = 0; i < q.options.length; i++)
                            if (q.correct.contains(i) ||
                                widget.answer.contains(i))
                              _ReviewOption(
                                text: q.options[i],
                                correct: q.correct.contains(i),
                                chosen: widget.answer.contains(i),
                              ),
                        if (!q.isChoice && !q.isOpen) ...[
                          if (widget.answer.isNotEmpty &&
                              !q.isCorrect(widget.answer))
                            _ReviewLines(
                              label: context.l10n.yourAnswer,
                              lines: q.describe(
                                widget.answer,
                                unassigned: context.l10n.nothingAssigned,
                              ),
                              correct: false,
                            ),
                          _ReviewLines(
                            label: context.l10n.correctSolution,
                            lines: q.describe(
                              q.solutionAnswer,
                              unassigned: context.l10n.nothingAssigned,
                            ),
                            correct: true,
                          ),
                        ],
                        if (!q.isOpen) const SizedBox(height: 8),
                        if (!q.isOpen)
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
                        NoteCard(
                          question: q,
                          padding: const EdgeInsets.only(top: 10),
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

/// Der Teil eines Fragetextes nach der ersten Zeile: Tabellen, Code oder
/// Angaben, auf die sich die Aufgabe bezieht.
String _restOf(String text) => text.substring(text.indexOf('\n')).trim();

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
        ? (chosen ? context.l10n.correctlyChosen : context.l10n.correctAnswer)
        : context.l10n.yourAnswer;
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
