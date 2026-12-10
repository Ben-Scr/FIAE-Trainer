import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/session.dart';
import '../logic/stats.dart';
import '../models/content.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'home_screen.dart';
import '../l10n/l10n.dart';

/// Themenübersicht mit Suche über Fächer, Kategorien, Themen und Fragen.
class TopicsScreen extends ConsumerStatefulWidget {
  const TopicsScreen({super.key});

  @override
  ConsumerState<TopicsScreen> createState() => _TopicsScreenState();
}

class _TopicsScreenState extends ConsumerState<TopicsScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = ref.watch(contentProvider);
    final data = ref.watch(appStoreProvider);
    final query = _query.trim().toLowerCase();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.page,
                16,
                AppSpace.page,
                16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.tabTopics,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 14),
                  AppSearchBar(
                    controller: _controller,
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppMotion.quick,
                child: query.isEmpty
                    ? ListView(
                        key: const ValueKey('faecher'),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpace.page,
                          0,
                          AppSpace.page,
                          32,
                        ),
                        children: [
                          for (final subject in content.subjects)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: SubjectCard(
                                subject: subject,
                                cards: data.cards,
                              ),
                            ),
                        ],
                      )
                    : _SearchResults(
                        key: ValueKey(query),
                        content: content,
                        query: query,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hit {
  _Hit({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.subjectId,
    this.scope,
    this.route,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final String subjectId;

  /// Entweder startet der Treffer direkt eine Sitzung ([scope]) oder er
  /// führt zu einer Seite ([route]).
  final Scope? scope;
  final String? route;
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({super.key, required this.content, required this.query});

  final Content content;
  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final topicHits = <_Hit>[];
    final questionHits = <_Hit>[];

    for (final subject in content.subjects) {
      for (final category in subject.categories) {
        if (category.title.toLowerCase().contains(query)) {
          topicHits.add(
            _Hit(
              title: category.title,
              subtitle: context.l10n.categoryIn(subject: subject.short),
              icon: categoryIcon(category.icon),
              subjectId: subject.id,
              scope: Scope(subjectId: subject.id, categoryId: category.id),
            ),
          );
        }
        for (final topic in category.topics) {
          final route = '/topic/${subject.id}/${category.id}/${topic.id}';
          if (topic.title.toLowerCase().contains(query)) {
            topicHits.add(
              _Hit(
                title: topic.title,
                subtitle: '${subject.short} · ${category.title}',
                icon: categoryIcon(category.icon),
                subjectId: subject.id,
                route: route,
              ),
            );
          }
          for (final q in topic.questions) {
            if (q.text.toLowerCase().contains(query)) {
              questionHits.add(
                _Hit(
                  title: q.text.split('\n').first,
                  subtitle: '${subject.short} · ${topic.title}',
                  icon: Icons.help_outline_rounded,
                  subjectId: subject.id,
                  scope: Scope(
                    subjectId: subject.id,
                    categoryId: category.id,
                    topicId: topic.id,
                    questionId: q.id,
                  ),
                ),
              );
            }
          }
        }
      }
    }

    if (topicHits.isEmpty && questionHits.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset('assets/images/empty_search.svg', width: 150),
              const SizedBox(height: 18),
              Text(
                context.l10n.nothingFound,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.nothingFoundHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget tile(_Hit hit) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => hit.route != null
            ? context.push(hit.route!)
            : context.push('/study', extra: hit.scope),
        child: Row(
          children: [
            IconBadge(
              icon: hit.icon,
              color: AppColors.subject(context, hit.subjectId),
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hit.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(hit.subtitle, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Icon(
              hit.route != null
                  ? Icons.chevron_right_rounded
                  : Icons.play_arrow_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.page, 0, AppSpace.page, 32),
      children: [
        if (topicHits.isNotEmpty) ...[
          _ResultHeader(context.l10n.tabTopics, topicHits.length),
          ...topicHits.map(tile),
        ],
        if (questionHits.isNotEmpty) ...[
          _ResultHeader(context.l10n.questions, questionHits.length),
          ...questionHits.map(tile),
        ],
      ],
    );
  }
}

class _ResultHeader extends StatelessWidget {
  const _ResultHeader(this.label, this.count);
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 10),
    child: Text(
      '${label.toUpperCase()} · $count',
      style: Theme.of(context).textTheme.labelSmall!
          .copyWith(letterSpacing: 0.8),
    ),
  );
}

/// Übersicht eines Fachs: Kategorien mit ihren Themen und deren Fortschritt.
class SubjectScreen extends ConsumerWidget {
  const SubjectScreen({super.key, required this.subjectId});
  final String subjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final content = ref.watch(contentProvider);
    final data = ref.watch(appStoreProvider);
    final subject = content.subject(subjectId);
    final color = AppColors.subject(context, subject.id);
    final progress = Progress.of(subject.questions, data.cards);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.back,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(subject.short),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.page, 4, AppSpace.page, 32),
        children: [
          Text(subject.title, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pill(
                label: context.l10n.shareOfFinalGrade(weight: subject.weight),
                color: color,
                icon: Icons.pie_chart_rounded,
              ),
              Pill(
                label: context.l10n.examMinutes(minutes: subject.examMinutes),
                color: color,
                icon: Icons.schedule_rounded,
              ),
            ],
          ),
          const SizedBox(height: 18),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.learningProgress,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      context.l10n.percent(value: progress.percent),
                      style: theme.textTheme.titleLarge!.copyWith(
                        color: color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                MasteryBar(progress: progress, color: color, height: 10),
                const SizedBox(height: 10),
                _Legend(progress: progress, color: color),
                const SizedBox(height: 16),
                AppButton(
                  label: context.l10n.practiceSubject,
                  icon: Icons.play_arrow_rounded,
                  color: color,
                  onPressed: () => context.push(
                    '/study',
                    extra: Scope(subjectId: subject.id),
                  ),
                ),
              ],
            ),
          ),
          SectionTitle(context.l10n.categories),
          for (final category in subject.categories)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CategoryCard(category: category, color: color),
            ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.progress, required this.color});
  final Progress progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget item(Color dot, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        item(color, context.l10n.progressSecure(n: progress.secure)),
        item(
          color.withValues(alpha: 0.38),
          context.l10n.progressLearning(n: progress.learning),
        ),
        item(
          theme.colorScheme.outlineVariant,
          context.l10n.progressFresh(n: progress.fresh),
        ),
      ],
    );
  }
}

class _CategoryCard extends ConsumerWidget {
  const _CategoryCard({required this.category, required this.color});
  final Category category;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cards = ref.watch(appStoreProvider.select((d) => d.cards));
    final progress = Progress.of(category.questions, cards);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(icon: categoryIcon(category.icon), color: color),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      context.l10n.questionsAndPercent(
                        n: progress.total,
                        percent: progress.percent,
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Pressable(
                semanticLabel: context.l10n.practiceItemSemantic(
                  name: category.title,
                ),
                onTap: () => context.push(
                  '/study',
                  extra: Scope(
                    subjectId: category.subjectId,
                    categoryId: category.id,
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    context.l10n.practice,
                    style: theme.textTheme.labelMedium!.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          MasteryBar(progress: progress, color: color),
          const SizedBox(height: 6),
          for (final topic in category.topics) ...[
            const Divider(height: 17),
            _TopicRow(
              topic: topic,
              color: color,
              progress: Progress.of(topic.questions, cards),
              onTap: () => context.push(
                '/topic/${category.subjectId}/${category.id}/${topic.id}',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({
    required this.topic,
    required this.color,
    required this.progress,
    required this.onTap,
  });

  final Topic topic;
  final Color color;
  final Progress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(topic.title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.questionsAndSecure(
                      n: progress.total,
                      secure: progress.secure,
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 56,
              child: MasteryBar(progress: progress, color: color, height: 6),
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

/// Seite eines Themas: Lernzettel, alle Fragen zum Ansehen und Auswählen,
/// unten der Start des Quiz über das ganze Thema.
class TopicScreen extends ConsumerWidget {
  const TopicScreen({
    super.key,
    required this.subjectId,
    required this.categoryId,
    required this.topicId,
  });

  final String subjectId;
  final String categoryId;
  final String topicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final content = ref.watch(contentProvider);
    final data = ref.watch(appStoreProvider);
    final subject = content.subject(subjectId);
    final category = content.category('$subjectId/$categoryId')!;
    final topic = category.topics.firstWhere((t) => t.id == topicId);
    final color = AppColors.subject(context, subjectId);
    final progress = Progress.of(topic.questions, data.cards);
    final scope = Scope(
      subjectId: subjectId,
      categoryId: categoryId,
      topicId: topicId,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.back,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text('${subject.short} · ${category.title}'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.page,
                  4,
                  AppSpace.page,
                  16,
                ),
                children: [
                  Text(topic.title, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 12),
                  MasteryBar(progress: progress, color: color, height: 6),
                  const SizedBox(height: 10),
                  _Legend(progress: progress, color: color),
                  if (topic.notes.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _NotesCard(notes: topic.notes, color: color),
                  ],
                  SectionTitle(
                    context.l10n.questions,
                    trailing: Text(
                      '${topic.questions.length}',
                      style: theme.textTheme.labelMedium!.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final (i, q) in topic.questions.indexed) ...[
                          if (i > 0) const Divider(indent: 16, endIndent: 16),
                          _QuestionRow(
                            question: q,
                            mastery: masteryOf(data.cards[q.id]),
                            color: color,
                            listed: data.mistakes.containsKey(q.id),
                            onTap: () => context.push(
                              '/study',
                              extra: Scope(
                                subjectId: subjectId,
                                categoryId: categoryId,
                                topicId: topicId,
                                questionId: q.id,
                              ),
                            ),
                            onToggleListed: () {
                              final listed = data.mistakes.containsKey(q.id);
                              ref
                                  .read(appStoreProvider.notifier)
                                  .setMistake(q.id, listed: !listed);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    margin: AppSpace.snackAboveButton,
                                    duration: const Duration(seconds: 2),
                                    content: Text(
                                      listed
                                          ? context.l10n.mistakeRemoved
                                          : context.l10n.mistakeAdded,
                                    ),
                                  ),
                                );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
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
              child: AppButton(
                label: context.l10n.startQuiz,
                icon: Icons.play_arrow_rounded,
                onPressed: () => context.push('/study', extra: scope),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Eine Frage in der Liste eines Themas. Ein Tipp startet genau diese
/// Frage, das Symbol rechts pflegt die Fehlerliste.
class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    required this.question,
    required this.mastery,
    required this.color,
    required this.listed,
    required this.onTap,
    required this.onToggleListed,
  });

  final Question question;
  final Mastery mastery;
  final Color color;
  final bool listed;
  final VoidCallback onTap;
  final VoidCallback onToggleListed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final (String state, Color dot) = switch (mastery) {
      Mastery.fresh => (
        context.l10n.masteryFresh,
        theme.colorScheme.outlineVariant,
      ),
      Mastery.learning => (
        context.l10n.masteryLearning,
        color.withValues(alpha: 0.45),
      ),
      Mastery.secure => (context.l10n.masterySecure, color),
    };
    final kind = switch (question.type) {
      QuestionType.single => context.l10n.typeSingle,
      QuestionType.multiple => context.l10n.typeMultiple,
      QuestionType.number => context.l10n.typeNumber,
      QuestionType.order => context.l10n.typeOrder,
      QuestionType.match => context.l10n.typeMatch,
    };
    return Row(
      children: [
        Expanded(
          child: Pressable(
            onTap: onTap,
            scale: 0.98,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question.text.split('\n').first,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: dot,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text('$state · $kind', style: theme.textTheme.labelSmall),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: listed
              ? context.l10n.removeFromMistakes
              : context.l10n.addToMistakes,
          icon: Icon(
            listed ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
            color: listed ? AppColors.errorOf(context) : muted,
          ),
          onPressed: onToggleListed,
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

/// Lernzettel eines Themas. Zugeklappt, damit die Fragen sofort zu sehen
/// sind; ein Tipp zeigt die Merksätze.
class _NotesCard extends StatefulWidget {
  const _NotesCard({required this.notes, required this.color});
  final List<String> notes;
  final Color color;

  @override
  State<_NotesCard> createState() => _NotesCardState();
}

class _NotesCardState extends State<_NotesCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Pressable(
            scale: 0.99,
            semanticLabel: _open
                ? context.l10n.notesCollapse
                : context.l10n.notesExpand,
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.sticky_note_2_outlined, color: widget.color),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.studyNotes,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.l10n.notesCount(n: widget.notes.length),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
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
                        for (final (i, note) in widget.notes.indexed)
                          Padding(
                            padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 9,
                                    right: 12,
                                  ),
                                  child: Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: widget.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    note,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                              ],
                            ),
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
