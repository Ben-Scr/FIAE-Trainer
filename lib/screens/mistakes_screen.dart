import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/session.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'study_screen.dart' show ReviewTile;
import '../l10n/l10n.dart';

/// Fehlerliste: alle Fragen, die zuletzt falsch beantwortet wurden und
/// seitdem noch nicht zweimal richtig.
class MistakesScreen extends ConsumerWidget {
  const MistakesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final content = ref.watch(contentProvider);
    final data = ref.watch(appStoreProvider);
    final questions = mistakeQuestions(content, data);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.back,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(context.l10n.mistakesTitle),
      ),
      body: questions.isEmpty
          ? Center(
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
                      context.l10n.noOpenMistakes,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.l10n.mistakesEmptyBody,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium!.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
            )
          : SafeArea(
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
                        Text(
                          context.l10n.openQuestions(n: questions.length),
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.l10n.mistakesHint,
                          style: theme.textTheme.bodySmall,
                        ),
                        for (final subject in content.subjects)
                          if (questions.any(
                            (q) => q.subjectId == subject.id,
                          )) ...[
                            SectionTitle(subject.short),
                            for (final q in questions.where(
                              (q) => q.subjectId == subject.id,
                            ))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: ReviewTile(
                                  key: ValueKey(q.id),
                                  question: q,
                                  onRemove: () {
                                    final store = ref.read(
                                      appStoreProvider.notifier,
                                    );
                                    store.setMistake(q.id, listed: false);
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          margin: AppSpace.snackAboveButton,
                                          content: Text(
                                            context.l10n.mistakeRemoved,
                                          ),
                                          action: SnackBarAction(
                                            label: context.l10n.undo,
                                            onPressed: () => store.setMistake(
                                              q.id,
                                              listed: true,
                                            ),
                                          ),
                                        ),
                                      );
                                  },
                                ),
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
                    child: AppButton(
                      label: context.l10n.reviewMistakes(
                        n: questions.length > maxDueSessionSize
                            ? maxDueSessionSize
                            : questions.length,
                      ),
                      icon: Icons.play_arrow_rounded,
                      onPressed: () =>
                          context.push('/study', extra: const Scope.mistakes()),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
