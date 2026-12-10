import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/fsrs.dart';
import '../logic/session.dart';
import '../logic/stats.dart';
import '../models/app_data.dart';
import '../models/content.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final content = ref.watch(contentProvider);
    final data = ref.watch(appStoreProvider);
    final now = ref.watch(clockProvider)();

    final streak = currentStreak(data.days, now);
    final todaySeconds = data.days[dayKey(now)]?.seconds ?? 0;
    final goalReached = todaySeconds >= streakGoalSeconds;
    final due = dueCount(content, data, now);
    final overall = weightedProgress(content, data.cards);
    final examDate = data.settings.examDate;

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
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _dateLabel(now),
                        style: theme.textTheme.labelMedium!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('Heute', style: theme.textTheme.headlineMedium),
                    ],
                  ),
                ),
                _StreakChip(
                  streak: streak,
                  onTap: () => _showStreakSheet(context, data.days, now),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _TodayCard(
              todaySeconds: todaySeconds,
              goalReached: goalReached,
              due: due,
              streak: streak,
            ),
            if (examDate != null) ...[
              const SizedBox(height: 12),
              _ExamCountdown(days: daysBetween(now, examDate)),
            ],
            SectionTitle(
              'Fächer',
              trailing: Text(
                '${(overall * 100).round()} % gesamt',
                style: theme.textTheme.labelMedium!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, subject) in content.subjects.indexed) ...[
                    if (i > 0) const Divider(indent: 18, endIndent: 18),
                    _SubjectRow(subject: subject, cards: data.cards),
                  ],
                ],
              ),
            ),
            const SectionTitle('Üben'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _ActionRow(
                    icon: Icons.replay_rounded,
                    color: AppColors.errorOf(context),
                    title: 'Fehlerliste',
                    detail: switch (data.mistakes.length) {
                      0 => 'Keine offenen Fehler',
                      1 => '1 Frage zuletzt falsch beantwortet',
                      final n => '$n Fragen zuletzt falsch beantwortet',
                    },
                    onTap: () => context.push('/mistakes'),
                  ),
                  const Divider(indent: 18, endIndent: 18),
                  _ActionRow(
                    icon: Icons.timer_rounded,
                    color: theme.colorScheme.primary,
                    title: 'Testprüfung',
                    detail: 'Auflösung und Note erst nach der Abgabe',
                    onTap: () => context.push('/exam'),
                  ),
                  const Divider(indent: 18, endIndent: 18),
                  _ActionRow(
                    icon: Icons.show_chart_rounded,
                    color: AppColors.successOf(context),
                    title: 'Prüfungsverlauf',
                    detail: switch (data.exams.length) {
                      0 => 'Noch keine Testprüfung abgegeben',
                      1 =>
                        '1 Testprüfung, zuletzt ${data.exams.first.percent} %',
                      final n =>
                        '$n Testprüfungen, zuletzt ${data.exams.first.percent} %',
                    },
                    onTap: () => context.push('/exam/history'),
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

const _weekdaysLong = [
  'Montag',
  'Dienstag',
  'Mittwoch',
  'Donnerstag',
  'Freitag',
  'Samstag',
  'Sonntag',
];
const _weekdaysShort = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
const _months = [
  'Januar',
  'Februar',
  'März',
  'April',
  'Mai',
  'Juni',
  'Juli',
  'August',
  'September',
  'Oktober',
  'November',
  'Dezember',
];

String _dateLabel(DateTime d) =>
    '${_weekdaysLong[d.weekday - 1]}, ${d.day}. ${_months[d.month - 1]}';

String _days(int n) => n == 1 ? '1 Tag' : '$n Tage';

/// Flamme mit Streak-Zahl oben rechts. Ein Tipp öffnet die Details.
class _StreakChip extends StatelessWidget {
  const _StreakChip({required this.streak, required this.onTap});
  final int streak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Pressable(
      onTap: onTap,
      scale: 0.92,
      semanticLabel: 'Streak: ${_days(streak)}. Details anzeigen',
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StreakFlame(active: streak > 0, size: 22, streak: streak),
            const SizedBox(width: 4),
            Text('$streak', style: theme.textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}

void _showStreakSheet(
  BuildContext context,
  Map<String, DayActivity> days,
  DateTime now,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // Über der Navigationsleiste anzeigen, nicht dahinter.
    useRootNavigator: true,
    builder: (context) => _StreakSheet(days: days, now: now),
  );
}

/// Details zur Streak: aktueller Stand, die letzten sieben Tage, Rekord.
class _StreakSheet extends StatelessWidget {
  const _StreakSheet({required this.days, required this.now});
  final Map<String, DayActivity> days;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final streak = currentStreak(days, now);
    final longest = longestStreak(days);
    final today = days[dayKey(now)]?.seconds ?? 0;
    final reachedToday = today >= streakGoalSeconds;
    final week = [
      for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i),
    ];

    final String status;
    if (reachedToday) {
      status = 'Heute zählt bereits. Morgen geht es weiter.';
    } else if (streak > 0) {
      status =
          'Noch ${formatClock(streakGoalSeconds - today)} Minuten lernen, sonst endet die Streak heute.';
    } else {
      status = 'Lerne heute 5 Minuten, um eine Streak zu starten.';
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StreakFlame(
                  active: streak > 0,
                  size: 52,
                  streak: streak,
                  alive: true,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_days(streak), style: theme.textTheme.displaySmall),
                      const SizedBox(height: 2),
                      Text(
                        'in Folge gelernt',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(status, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 22),
            Row(
              children: [
                for (final (i, day) in week.indexed)
                  Expanded(
                    child: _DayMark(
                      label: _weekdaysShort[day.weekday - 1],
                      seconds: days[dayKey(day)]?.seconds ?? 0,
                      today: i == 6,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            const Divider(),
            _SheetRow(
              label: 'Heute gelernt',
              value: '${formatClock(today.clamp(0, 5999))} min',
            ),
            const Divider(),
            _SheetRow(label: 'Längste Streak', value: _days(longest)),
            const Divider(),
            const SizedBox(height: 14),
            Text(
              'Ein Tag zählt, sobald du mindestens 5 Minuten gelernt hast.',
              style: theme.textTheme.bodySmall!.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayMark extends StatelessWidget {
  const _DayMark({
    required this.label,
    required this.seconds,
    required this.today,
  });
  final String label;
  final int seconds;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reached = seconds >= streakGoalSeconds;
    final started = seconds > 0 && !reached;
    return Semantics(
      label:
          '$label: ${reached
              ? 'Ziel erreicht'
              : started
              ? 'angefangen'
              : 'nicht gelernt'}',
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: reached ? AppColors.flame : Colors.transparent,
              border: Border.all(
                width: 2,
                color: reached
                    ? AppColors.flame
                    : started
                    ? AppColors.flame.withValues(alpha: 0.55)
                    : theme.colorScheme.outlineVariant,
              ),
            ),
            child: reached
                ? const Icon(Icons.check_rounded, size: 20, color: Colors.white)
                : null,
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall!.copyWith(
              color: today ? theme.colorScheme.onSurface : null,
              fontWeight: today ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetRow extends StatelessWidget {
  const _SheetRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.todaySeconds,
    required this.goalReached,
    required this.due,
    required this.streak,
  });

  final int todaySeconds;
  final bool goalReached;
  final int due;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String headline;
    final String detail;
    if (goalReached) {
      headline = 'Tagesziel erreicht';
      detail = streak == 1
          ? 'Deine Streak startet heute. Morgen geht es weiter.'
          : 'Deine Streak steht bei $streak Tagen.';
    } else {
      headline =
          'Noch ${formatClock(streakGoalSeconds - todaySeconds)} Minuten';
      detail = 'Dann zählt der Tag für deine Streak.';
    }

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              ProgressRing(
                value: todaySeconds / streakGoalSeconds,
                color: AppColors.flame,
                size: 88,
                stroke: 7,
                child: Text(
                  formatClock(todaySeconds.clamp(0, 5999)),
                  style: theme.textTheme.titleLarge!.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(headline, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(detail, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (due > 0)
            AppButton(
              label: due == 1 ? '1 Frage lernen' : '$due Fragen lernen',
              icon: Icons.play_arrow_rounded,
              onPressed: () => context.push('/study', extra: const Scope.all()),
            )
          else
            AppButton(
              label: 'Alles wiederholt. Thema üben',
              icon: Icons.menu_book_rounded,
              kind: ButtonKind.tonal,
              onPressed: () => context.go('/topics'),
            ),
        ],
      ),
    );
  }
}

/// Zeile eines Fachs in der Liste auf dem Startbildschirm.
class _SubjectRow extends StatelessWidget {
  const _SubjectRow({required this.subject, required this.cards});
  final Subject subject;
  final Map<String, CardState> cards;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppColors.subject(context, subject.id);
    final progress = Progress.of(subject.questions, cards);
    return Pressable(
      onTap: () => context.push('/subject/${subject.id}'),
      scale: 0.98,
      semanticLabel: '${subject.short}, ${progress.percent} Prozent',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
        child: Row(
          children: [
            Icon(subjectIcon(subject.id), color: color, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          subject.short,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        '${progress.percent} %',
                        style: theme.textTheme.labelMedium!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  MasteryBar(progress: progress, color: color, height: 5),
                  const SizedBox(height: 8),
                  Text(
                    '${progress.secure} sicher · ${progress.learning} in Arbeit · ${progress.fresh} neu',
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _ExamCountdown extends StatelessWidget {
  const _ExamCountdown({required this.days});
  final int days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = switch (days) {
      < 0 => 'Dein Prüfungstermin liegt in der Vergangenheit.',
      0 => 'Heute ist Prüfung. Viel Erfolg!',
      1 => 'Morgen ist Prüfung.',
      _ => 'Noch $days Tage bis zur Prüfung',
    };
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Icon(Icons.event_rounded, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.titleSmall)),
        ],
      ),
    );
  }
}

/// Karte eines Fachs mit Fortschrittsbalken. Führt zur Fachübersicht.
class SubjectCard extends StatelessWidget {
  const SubjectCard({super.key, required this.subject, required this.cards});

  final Subject subject;
  final Map<String, CardState> cards;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppColors.subject(context, subject.id);
    final progress = Progress.of(subject.questions, cards);
    return AppCard(
      onTap: () => context.push('/subject/${subject.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(icon: subjectIcon(subject.id), color: color),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(subject.short, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      subject.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${progress.percent} %',
                style: theme.textTheme.titleMedium!.copyWith(color: color),
              ),
            ],
          ),
          const SizedBox(height: 14),
          MasteryBar(progress: progress, color: color),
          const SizedBox(height: 8),
          Text(
            '${progress.secure} sicher · ${progress.learning} in Arbeit · ${progress.fresh} neu',
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

/// Zeile mit Icon, Titel und Zusatz, die zu einer anderen Seite führt.
class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(detail, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
