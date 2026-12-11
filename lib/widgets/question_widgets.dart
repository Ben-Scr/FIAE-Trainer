import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'rich_content.dart';
import '../l10n/l10n.dart';

enum OptionState {
  /// Noch nicht gewählt.
  idle,

  /// Gewählt, aber noch nicht aufgelöst.
  selected,

  /// Aufgelöst: gewählt und richtig.
  correct,

  /// Aufgelöst: gewählt und falsch.
  wrong,

  /// Aufgelöst: richtig, aber nicht gewählt.
  missed,

  /// Aufgelöst: falsch und nicht gewählt.
  dimmed,
}

/// Eine Antwortmöglichkeit. Farbe und Rand blenden bei jedem Zustandswechsel
/// weich über, eine falsche Antwort schüttelt sich kurz, und das Ergebnis-Icon
/// springt rechts herein.
class AnswerOption extends StatelessWidget {
  const AnswerOption({
    super.key,
    required this.index,
    required this.text,
    required this.state,
    required this.multiple,
    required this.onTap,
  });

  final int index;
  final String text;
  final OptionState state;
  final bool multiple;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final success = AppColors.successOf(context);
    final error = AppColors.errorOf(context);

    final (Color accent, bool filled) = switch (state) {
      OptionState.idle || OptionState.dimmed => (scheme.outlineVariant, false),
      OptionState.selected => (scheme.primary, true),
      OptionState.correct || OptionState.missed => (success, true),
      OptionState.wrong => (error, true),
    };
    final highlighted =
        state != OptionState.idle && state != OptionState.dimmed;
    final IconData? resultIcon = switch (state) {
      OptionState.correct => Icons.check_circle_rounded,
      OptionState.missed => Icons.check_circle_outline_rounded,
      OptionState.wrong => Icons.cancel_rounded,
      _ => null,
    };
    final letter = String.fromCharCode(65 + index);

    final tile = AnimatedContainer(
      duration: AppMotion.quick,
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: highlighted
            ? accent.withValues(
                alpha: state == OptionState.missed ? 0.06 : 0.10,
              )
            : scheme.surface,
        borderRadius: BorderRadius.circular(AppSpace.radiusSmall + 2),
        border: Border.all(color: accent, width: highlighted ? 2 : 1.5),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: AppMotion.quick,
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: filled && state != OptionState.missed
                  ? accent
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(multiple ? 9 : 15),
              border: Border.all(
                color: highlighted
                    ? accent
                    : scheme.onSurfaceVariant.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: Text(
              letter,
              style: theme.textTheme.labelMedium!.copyWith(
                fontWeight: FontWeight.w700,
                color: filled && state != OptionState.missed
                    ? (state == OptionState.selected
                          ? scheme.onPrimary
                          : Colors.white)
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AnimatedOpacity(
              duration: AppMotion.quick,
              opacity: state == OptionState.dimmed ? 0.55 : 1,
              child: ContentText(
                text,
                style: theme.textTheme.bodyLarge!.copyWith(
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                ),
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: AppMotion.medium,
            switchInCurve: Curves.elasticOut,
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: resultIcon == null
                ? const SizedBox(width: 0, height: 24, key: ValueKey('kein'))
                : Padding(
                    key: ValueKey(resultIcon),
                    padding: const EdgeInsets.only(left: 8),
                    child: Icon(resultIcon, color: accent, size: 24),
                  ),
          ),
        ],
      ),
    );

    final shaken = state == OptionState.wrong
        ? TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 420),
            builder: (context, t, child) => Transform.translate(
              offset: Offset(math.sin(t * math.pi * 4) * 6 * (1 - t), 0),
              child: child,
            ),
            child: tile,
          )
        : tile;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: state == OptionState.selected,
        child: Pressable(
          onTap: onTap,
          scale: 0.98,
          semanticLabel: context.l10n.answerSemantic(letter: letter),
          child: shaken,
        ),
      ),
    );
  }
}

/// Fragetext in Bold. Code (Pseudocode oder SQL) steht in einem eigenen
/// Kasten mit fester Zeichenbreite, ein Bild zur Frage darunter.
class QuestionText extends StatelessWidget {
  const QuestionText(this.question, {super.key});
  final Question question;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichContent(
          question.text,
          style: theme.textTheme.headlineSmall,
          codeAfterBlankLine: true,
        ),
        if (question.image != null) ...[
          const SizedBox(height: 14),
          QuestionImage(asset: question.image!, label: question.imageAlt ?? ''),
        ],
        if (_instruction(question.type, context.l10n) case (
          final icon,
          final label,
        )) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Kurze Arbeitsanweisung unter dem Fragetext, wo sie nicht selbsterklärend
/// ist.
(IconData, String)? _instruction(QuestionType type, AppLocalizations l) =>
    switch (type) {
      QuestionType.single => null,
      QuestionType.multiple => (Icons.checklist_rounded, l.instructionMultiple),
      QuestionType.number => (Icons.pin_outlined, l.instructionNumber),
      QuestionType.order => (Icons.swap_vert_rounded, l.instructionOrder),
      QuestionType.match => (Icons.compare_arrows_rounded, l.instructionMatch),
      QuestionType.open => (Icons.edit_note_rounded, l.instructionOpen),
    };

/// Mehrzeiliges Feld für die eigene Antwort auf eine offene Aufgabe.
class OpenAnswerField extends StatefulWidget {
  const OpenAnswerField({
    super.key,
    required this.text,
    required this.onChanged,
    this.readOnly = false,
  });

  final String text;
  final ValueChanged<String> onChanged;
  final bool readOnly;

  @override
  State<OpenAnswerField> createState() => _OpenAnswerFieldState();
}

class _OpenAnswerFieldState extends State<OpenAnswerField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: _fieldDecoration(
        context,
        active: !widget.readOnly && _controller.text.trim().isNotEmpty,
      ),
      child: TextField(
        controller: _controller,
        readOnly: widget.readOnly,
        minLines: 4,
        maxLines: 14,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        style: theme.textTheme.bodyLarge,
        cursorColor: theme.colorScheme.primary,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: context.l10n.openAnswerHint,
          hintMaxLines: 3,
          hintStyle: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
          ),
        ),
        onChanged: (text) {
          widget.onChanged(text);
          setState(() {});
        },
      ),
    );
  }
}

String selfRatingLabel(SelfRating rating, AppLocalizations l) =>
    switch (rating) {
      SelfRating.none => l.selfNone,
      SelfRating.partly => l.selfPartly,
      SelfRating.solved => l.selfSolved,
      SelfRating.easy => l.selfEasy,
    };

Color selfRatingColor(BuildContext context, SelfRating rating) =>
    switch (rating) {
      SelfRating.none => AppColors.errorOf(context),
      SelfRating.partly => AppColors.learning,
      SelfRating.solved => AppColors.successOf(context),
      SelfRating.easy => Theme.of(context).colorScheme.primary,
    };

IconData _selfRatingIcon(SelfRating rating) => switch (rating) {
  SelfRating.none => Icons.close_rounded,
  SelfRating.partly => Icons.remove_rounded,
  SelfRating.solved => Icons.check_rounded,
  SelfRating.easy => Icons.bolt_rounded,
};

/// Knöpfe zur Selbsteinschätzung nach dem Vergleich mit der Musterlösung.
/// Mit [detail] steht unter jedem Knopf eine Zusatzzeile, etwa die Punkte.
class SelfRatingBar extends StatelessWidget {
  const SelfRatingBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.detail,
  });

  final List<SelfRating> options;
  final SelfRating? selected;
  final ValueChanged<SelfRating> onSelected;
  final String Function(SelfRating)? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, option) in options.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Builder(
              builder: (context) {
                final color = selfRatingColor(context, option);
                final active = option == selected;
                return Semantics(
                  selected: active,
                  child: Pressable(
                    onTap: () => onSelected(option),
                    child: AnimatedContainer(
                      duration: AppMotion.quick,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: active ? 0.20 : 0.08),
                        borderRadius: BorderRadius.circular(
                          AppSpace.radiusSmall + 2,
                        ),
                        border: Border.all(
                          color: active ? color : color.withValues(alpha: 0.4),
                          width: active ? 2 : 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(_selfRatingIcon(option), color: color, size: 22),
                          const SizedBox(height: 4),
                          Text(
                            selfRatingLabel(option, context.l10n),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelMedium!.copyWith(
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                          if (detail != null)
                            Text(
                              detail!(option),
                              style: theme.textTheme.labelSmall,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

/// Auflösung einer offenen Aufgabe: Musterlösung, die entscheidenden Punkte
/// und, wenn schon bewertet, die eigene Einschätzung.
class SolutionPanel extends StatelessWidget {
  const SolutionPanel({super.key, required this.question, this.rating});

  final Question question;
  final SelfRating? rating;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rating = this.rating;
    final color = rating == null
        ? theme.colorScheme.primary
        : selfRatingColor(context, rating);
    final label = theme.textTheme.labelSmall!.copyWith(letterSpacing: 0.8);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpace.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (rating != null) ...[
            Row(
              children: [
                Icon(_selfRatingIcon(rating), color: color, size: 24),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    context.l10n.selfRatedAs(
                      rating: selfRatingLabel(rating, context.l10n),
                    ),
                    style: theme.textTheme.titleMedium!.copyWith(color: color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          Text(context.l10n.modelSolution, style: label),
          const SizedBox(height: 6),
          RichContent(question.modelAnswer),
          if (question.keyPoints.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(context.l10n.keyPoints, style: label),
            const SizedBox(height: 6),
            for (final point in question.keyPoints)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: AppColors.successOf(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(point, style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
          ],
          if (question.explanation.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(context.l10n.remark, style: label),
            const SizedBox(height: 4),
            Text(question.explanation, style: theme.textTheme.bodyMedium),
          ],
          if (question.source != null) ...[
            const SizedBox(height: 12),
            Pill(
              label: question.source!,
              color: theme.colorScheme.onSurfaceVariant,
              icon: Icons.menu_book_rounded,
            ),
          ],
        ],
      ),
    );
  }
}

/// Die in der App notierte Antwort auf eine offene Aufgabe, zum Vergleich
/// mit der Musterlösung.
class OwnAnswer extends StatelessWidget {
  const OwnAnswer(this.text, {super.key});
  final String? text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = this.text?.trim() ?? '';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpace.radiusSmall + 2),
        border: Border.all(color: theme.colorScheme.outlineVariant, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.yourAnswer,
            style: theme.textTheme.labelSmall!.copyWith(letterSpacing: 0.8),
          ),
          const SizedBox(height: 4),
          Text(
            text.isEmpty ? context.l10n.nothingNoted : text,
            style: theme.textTheme.bodyLarge!.copyWith(
              color: text.isEmpty ? theme.colorScheme.onSurfaceVariant : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Auflösung nach einer Antwort: Ergebnis, gezielter Hinweis zur gewählten
/// falschen Antwort, Erklärung und Quelle.
class ExplanationPanel extends StatelessWidget {
  const ExplanationPanel({
    super.key,
    required this.question,
    required this.answer,
    this.showVerdict = true,
  });

  final Question question;

  /// Die gegebene Antwort, siehe [QuestionType].
  final List<int> answer;
  final bool showVerdict;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final correct = question.isCorrect(answer);
    final selected = question.isChoice ? answer.toSet() : const <int>{};
    // Bei Zahl und Reihenfolge steht die Lösung nirgends sonst, deshalb
    // wird sie nach einer falschen Antwort hier genannt.
    final solution =
        !correct &&
            (question.type == QuestionType.number ||
                question.type == QuestionType.order)
        ? question.describe(
            question.solutionAnswer,
            unassigned: context.l10n.nothingAssigned,
          )
        : const <String>[];
    final color = correct
        ? AppColors.successOf(context)
        : AppColors.errorOf(context);
    final wrongPicks =
        selected
            .where(
              (i) => !question.correct.contains(i) && question.hints[i] != null,
            )
            .toList()
          ..sort();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpace.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showVerdict) ...[
            Row(
              children: [
                Icon(
                  correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: color,
                  size: 26,
                ),
                const SizedBox(width: 8),
                Text(
                  correct
                      ? context.l10n.feedbackCorrect
                      : !question.isComplete(answer)
                      ? context.l10n.feedbackUnanswered
                      : context.l10n.feedbackWrong,
                  style: theme.textTheme.titleLarge!.copyWith(color: color),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          for (final i in wrongPicks) ...[
            // Die Antworten werden gemischt angezeigt, deshalb wird die
            // gewählte Antwort zitiert und nicht über ihren Buchstaben benannt.
            Text(
              context.l10n.yourAnswerQuoted(answer: question.options[i]),
              style: theme.textTheme.labelMedium!.copyWith(color: color),
            ),
            const SizedBox(height: 4),
            RichContent(question.hints[i]!),
            const SizedBox(height: 14),
          ],
          if (solution.isNotEmpty) ...[
            Text(
              context.l10n.correctIs,
              style: theme.textTheme.labelMedium!.copyWith(
                color: AppColors.successOf(context),
              ),
            ),
            const SizedBox(height: 4),
            for (final line in solution)
              Text(
                line,
                style: theme.textTheme.bodyLarge!.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            const SizedBox(height: 14),
          ],
          Text(
            context.l10n.whyIsThat,
            style: theme.textTheme.labelSmall!.copyWith(letterSpacing: 0.8),
          ),
          const SizedBox(height: 4),
          RichContent(question.explanation),
          if (question.source != null) ...[
            const SizedBox(height: 12),
            Pill(
              label: question.source!,
              color: theme.colorScheme.onSurfaceVariant,
              icon: Icons.menu_book_rounded,
            ),
          ],
        ],
      ),
    );
  }
}

/// Zustand einer Antwortmöglichkeit nach der Auflösung.
OptionState resolvedState(Question q, Set<int> selected, int index) {
  final isCorrect = q.correct.contains(index);
  final isSelected = selected.contains(index);
  if (isSelected) return isCorrect ? OptionState.correct : OptionState.wrong;
  return isCorrect ? OptionState.missed : OptionState.dimmed;
}

/// Eingabe der Antwort, passend zur Art der Frage.
///
/// [order] ist die gemischte Anzeige-Reihenfolge der Einträge, [answer] die
/// aktuelle Antwort (siehe [QuestionType]). Ist [resolved] gesetzt, wird die
/// Auflösung gezeigt und nichts lässt sich mehr ändern.
class AnswerInput extends StatelessWidget {
  const AnswerInput({
    super.key,
    required this.question,
    required this.order,
    required this.answer,
    required this.resolved,
    required this.onChanged,
  });

  final Question question;
  final List<int> order;
  final List<int> answer;
  final bool resolved;
  final ValueChanged<List<int>> onChanged;

  void _toggle(int option) {
    if (question.type == QuestionType.single) {
      onChanged([option]);
    } else {
      final next = List.of(answer);
      if (!next.remove(option)) next.add(option);
      onChanged(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (question.type) {
      case QuestionType.single:
      case QuestionType.multiple:
        final selected = answer.toSet();
        return Column(
          children: [
            for (var position = 0; position < order.length; position++)
              AnswerOption(
                index: position,
                text: question.options[order[position]],
                multiple: question.type == QuestionType.multiple,
                state: resolved
                    ? resolvedState(question, selected, order[position])
                    : selected.contains(order[position])
                    ? OptionState.selected
                    : OptionState.idle,
                onTap: resolved ? null : () => _toggle(order[position]),
              ),
          ],
        );
      case QuestionType.number:
        return _NumberInput(
          question: question,
          answer: answer,
          resolved: resolved,
          onChanged: onChanged,
        );
      case QuestionType.order:
        return _OrderInput(
          question: question,
          answer: answer.length == question.options.length ? answer : order,
          resolved: resolved,
          onChanged: onChanged,
        );
      case QuestionType.match:
        return _MatchInput(
          question: question,
          order: order,
          answer: answer.length == question.options.length
              ? answer
              : List.filled(question.options.length, -1),
          resolved: resolved,
          onChanged: onChanged,
        );
      case QuestionType.open:
        // Offene Aufgaben haben ein eigenes Textfeld, siehe [OpenAnswerField].
        return const SizedBox.shrink();
    }
  }
}

/// Farbe und Rahmen eines Eingabe-Elements je nach Zustand.
BoxDecoration _fieldDecoration(
  BuildContext context, {
  required bool active,
  bool? verdict,
}) {
  final scheme = Theme.of(context).colorScheme;
  final Color accent = switch (verdict) {
    true => AppColors.successOf(context),
    false => AppColors.errorOf(context),
    null => active ? scheme.primary : scheme.outlineVariant,
  };
  final highlighted = verdict != null || active;
  return BoxDecoration(
    color: highlighted ? accent.withValues(alpha: 0.10) : scheme.surface,
    borderRadius: BorderRadius.circular(AppSpace.radiusSmall + 2),
    border: Border.all(color: accent, width: highlighted ? 2 : 1.5),
  );
}

class _NumberInput extends StatefulWidget {
  const _NumberInput({
    required this.question,
    required this.answer,
    required this.resolved,
    required this.onChanged,
  });

  final Question question;
  final List<int> answer;
  final bool resolved;
  final ValueChanged<List<int>> onChanged;

  @override
  State<_NumberInput> createState() => _NumberInputState();
}

class _NumberInputState extends State<_NumberInput> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.answer.length == 1
        ? formatThousandths(widget.answer.first)
        : '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = widget.question;
    final verdict = widget.resolved ? q.isCorrect(widget.answer) : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: _fieldDecoration(
          context,
          active: widget.answer.isNotEmpty,
          verdict: verdict,
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                readOnly: widget.resolved,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                textInputAction: TextInputAction.done,
                style: theme.textTheme.headlineSmall,
                cursorColor: theme.colorScheme.primary,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: context.l10n.numberHint,
                  hintStyle: theme.textTheme.headlineSmall!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.5,
                    ),
                  ),
                ),
                onChanged: (text) {
                  final value = parseNumberInput(text);
                  widget.onChanged(value == null ? const [] : [value]);
                },
              ),
            ),
            if (q.unit != null)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  q.unit!,
                  style: theme.textTheme.titleMedium!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            if (verdict != null)
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Icon(
                  verdict ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: verdict
                      ? AppColors.successOf(context)
                      : AppColors.errorOf(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OrderInput extends StatelessWidget {
  const _OrderInput({
    required this.question,
    required this.answer,
    required this.resolved,
    required this.onChanged,
  });

  final Question question;
  final List<int> answer;
  final bool resolved;
  final ValueChanged<List<int>> onChanged;

  void _move(int from, int to) {
    if (to < 0 || to >= answer.length) return;
    final next = List.of(answer);
    next.insert(to, next.removeAt(from));
    onChanged(next);
  }

  Widget _tile(BuildContext context, int position, {Widget? handle}) {
    final theme = Theme.of(context);
    final item = answer[position];
    final verdict = resolved ? item == position : null;
    return Padding(
      key: ValueKey(item),
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        decoration: _fieldDecoration(context, active: false, verdict: verdict),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Text(
                '${position + 1}.',
                style: theme.textTheme.titleMedium!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: ContentText(
                  question.options[item],
                  style: theme.textTheme.bodyLarge!.copyWith(
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
              ),
            ),
            if (verdict != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  verdict ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: verdict
                      ? AppColors.successOf(context)
                      : AppColors.errorOf(context),
                ),
              )
            else
              ?handle,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (resolved) {
      return Column(
        children: [for (var i = 0; i < answer.length; i++) _tile(context, i)],
      );
    }
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return ReorderableListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      proxyDecorator: (child, _, _) =>
          Material(color: Colors.transparent, child: child),
      onReorderItem: _move,
      children: [
        for (var i = 0; i < answer.length; i++)
          ReorderableDelayedDragStartListener(
            key: ValueKey(answer[i]),
            index: i,
            child: _tile(
              context,
              i,
              handle: ReorderableDragStartListener(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Icon(Icons.drag_indicator_rounded, color: muted),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MatchInput extends StatelessWidget {
  const _MatchInput({
    required this.question,
    required this.order,
    required this.answer,
    required this.resolved,
    required this.onChanged,
  });

  final Question question;
  final List<int> order;
  final List<int> answer;
  final bool resolved;
  final ValueChanged<List<int>> onChanged;

  Future<void> _pick(BuildContext context, int left) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (context) => _MatchSheet(
        title: question.lefts[left],
        options: [for (final i in order) (i, question.options[i])],
        current: answer[left],
        taken: {
          for (final (i, right) in answer.indexed)
            if (i != left && right >= 0) right,
        },
      ),
    );
    if (picked == null) return;
    final next = List.of(answer);
    // Jeder rechte Eintrag passt zu genau einem linken: Eine bereits
    // vergebene Zuordnung wandert zum neuen Platz.
    for (var i = 0; i < next.length; i++) {
      if (next[i] == picked) next[i] = -1;
    }
    next[left] = picked;
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Column(
      children: [
        for (var left = 0; left < question.lefts.length; left++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(question.lefts[left], style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Pressable(
                  onTap: resolved ? null : () => _pick(context, left),
                  scale: 0.98,
                  semanticLabel: context.l10n.matchSemantic(
                    item: question.lefts[left],
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(14, 13, 10, 13),
                    decoration: _fieldDecoration(
                      context,
                      active: answer[left] >= 0,
                      verdict: resolved ? answer[left] == left : null,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: ContentText(
                            answer[left] >= 0
                                ? question.options[answer[left]]
                                : context.l10n.select,
                            style: theme.textTheme.bodyLarge!.copyWith(
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                              color: answer[left] >= 0 ? null : muted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (!resolved)
                          Icon(Icons.unfold_more_rounded, color: muted)
                        else
                          Icon(
                            answer[left] == left
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: answer[left] == left
                                ? AppColors.successOf(context)
                                : AppColors.errorOf(context),
                          ),
                      ],
                    ),
                  ),
                ),
                if (resolved && answer[left] != left)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 2),
                    child: Text(
                      context.l10n.correctValue(value: question.options[left]),
                      style: theme.textTheme.labelMedium!.copyWith(
                        color: AppColors.successOf(context),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Auswahl des passenden rechten Eintrags für einen linken.
class _MatchSheet extends StatelessWidget {
  const _MatchSheet({
    required this.title,
    required this.options,
    required this.current,
    required this.taken,
  });

  final String title;
  final List<(int, String)> options;
  final int current;
  final Set<int> taken;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Text(context.l10n.whatMatches, style: theme.textTheme.bodySmall),
            const SizedBox(height: 2),
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 14),
            for (final (index, text) in options)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Pressable(
                  onTap: () => Navigator.of(context).pop(index),
                  scale: 0.98,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: _fieldDecoration(
                      context,
                      active: index == current,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ContentText(
                          text,
                          style: theme.textTheme.bodyLarge!.copyWith(
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                          ),
                        ),
                        if (taken.contains(index))
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              context.l10n.alreadyAssigned,
                              style: theme.textTheme.labelSmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
