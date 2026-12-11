import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../logic/fsrs.dart';
import '../logic/stats.dart';
import '../models/content.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Farbe einer Prognose: grün ab bestanden, sonst rot.
Color readinessColor(BuildContext context, Readiness readiness) =>
    readiness.grade.passed
    ? AppColors.successOf(context)
    : AppColors.errorOf(context);

/// Prüfungsreife: geschätztes Ergebnis insgesamt und je Fach, dazu die
/// Themen, in denen das Gelernte am schlechtesten sitzt.
class ReadinessScreen extends ConsumerWidget {
  const ReadinessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final content = ref.watch(contentProvider);
    final data = ref.watch(appStoreProvider);
    final now = ref.watch(clockProvider)();
    final muted = theme.colorScheme.onSurfaceVariant;

    final overall = Readiness.overall(content, data.cards, now);
    final weak = weakestTopics(content, data.cards, now, count: 5);
    final examDate = data.settings.examDate;
    final daysLeft = examDate == null ? null : daysBetween(now, examDate);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.back,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(context.l10n.readinessTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.page, 8, AppSpace.page, 32),
        children: [
          AppCard(
            padding: const EdgeInsets.all(22),
            child: overall.hasData
                ? _Overall(readiness: overall, daysLeft: daysLeft)
                : Column(
                    children: [
                      Icon(Icons.insights_rounded, size: 56, color: muted),
                      const SizedBox(height: 12),
                      Text(
                        context.l10n.readinessNoData(n: readinessMinSeen),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
          ),
          SectionTitle(context.l10n.readinessBySubject),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, subject) in content.subjects.indexed) ...[
                  if (i > 0) const Divider(indent: 18, endIndent: 18),
                  _SubjectRow(
                    subject: subject,
                    readiness: Readiness.of(subject.questions, data.cards, now),
                  ),
                ],
              ],
            ),
          ),
          SectionTitle(context.l10n.readinessWeakTopics),
          if (weak.isEmpty)
            Text(
              context.l10n.readinessNoWeak,
              style: theme.textTheme.bodyMedium!.copyWith(color: muted),
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, entry) in weak.indexed) ...[
                    if (i > 0) const Divider(indent: 18, endIndent: 18),
                    _TopicRow(entry: entry),
                  ],
                ],
              ),
            ),
          SectionTitle(context.l10n.readinessHowTitle),
          Text(
            context.l10n.readinessHowBody,
            style: theme.textTheme.bodyMedium!.copyWith(color: muted),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: context.l10n.readinessStartSimulation,
            icon: Icons.timer_rounded,
            kind: ButtonKind.tonal,
            onPressed: () => context.push('/exam'),
          ),
        ],
      ),
    );
  }
}

class _Overall extends StatelessWidget {
  const _Overall({required this.readiness, required this.daysLeft});
  final Readiness readiness;
  final int? daysLeft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = readinessColor(context, readiness);
    final grade = readiness.grade;
    final daysLeft = this.daysLeft;
    return Column(
      children: [
        ProgressRing(
          value: readiness.value,
          color: color,
          size: 150,
          stroke: 13,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '≈ ${context.l10n.percent(value: readiness.percent)}',
                style: theme.textTheme.headlineMedium!.copyWith(color: color),
              ),
              Text(
                '${context.l10n.grade} ${grade.value}',
                style: theme.textTheme.labelMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          context.l10n.readinessGrade(
            grade: grade.value,
            label: grade.label(context.l10n),
          ),
          style: theme.textTheme.titleLarge!.copyWith(color: color),
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.readinessHeadline,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        if (daysLeft != null && daysLeft > 1) ...[
          const SizedBox(height: 4),
          Text(
            context.l10n.examInDays(days: daysLeft),
            style: theme.textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 18),
        Row(
          children: [
            _Figure(
              value: context.l10n.percent(value: readiness.coveragePercent),
              label: context.l10n.readinessCoverage,
            ),
            _Figure(
              value: context.l10n.percent(value: readiness.retentionPercent),
              label: context.l10n.readinessRetention,
            ),
          ],
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge!.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }
}

/// Balken mit zwei Schichten: blass der gelernte Stoff, kräftig der Teil,
/// der davon voraussichtlich sitzt.
class _ReadinessBar extends StatelessWidget {
  const _ReadinessBar({required this.readiness, required this.color});
  final Readiness readiness;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final track = Theme.of(context).colorScheme.outlineVariant;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 6,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: track)),
            FractionallySizedBox(
              widthFactor: readiness.coverage.clamp(0.0, 1.0),
              child: ColoredBox(
                color: color.withValues(alpha: 0.35),
                child: const SizedBox.expand(),
              ),
            ),
            FractionallySizedBox(
              widthFactor: readiness.value.clamp(0.0, 1.0),
              child: ColoredBox(color: color, child: const SizedBox.expand()),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectRow extends StatelessWidget {
  const _SubjectRow({required this.subject, required this.readiness});
  final Subject subject;
  final Readiness readiness;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppColors.subject(context, subject.id);
    return Pressable(
      onTap: () => context.push('/subject/${subject.id}'),
      scale: 0.98,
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
                        readiness.hasData
                            ? context.l10n.readinessValue(
                                percent: readiness.percent,
                                grade: readiness.grade.value,
                              )
                            : context.l10n.readinessSubjectNoData,
                        style: theme.textTheme.labelMedium!.copyWith(
                          color: readiness.hasData
                              ? readinessColor(context, readiness)
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  _ReadinessBar(readiness: readiness, color: color),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.readinessSubjectDetail(
                      coverage: readiness.coveragePercent,
                      retention: readiness.retentionPercent,
                    ),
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

class _TopicRow extends StatelessWidget {
  const _TopicRow({required this.entry});
  final TopicReadiness entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppColors.subject(context, entry.subject.id);
    return Pressable(
      onTap: () => context.push(
        '/topic/${entry.subject.id}/${entry.category.id}/${entry.topic.id}',
      ),
      scale: 0.98,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
        child: Row(
          children: [
            Icon(categoryIcon(entry.category.icon), color: color, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.topic.title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.readinessTopicDetail(
                      subject: entry.subject.short,
                      percent: entry.readiness.retentionPercent,
                    ),
                    style: theme.textTheme.bodySmall,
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
