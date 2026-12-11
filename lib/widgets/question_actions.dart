import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../logic/markup.dart';
import '../logic/report.dart';
import '../models/content.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'rich_content.dart';

/// Öffnet eine Adresse außerhalb der App. In Tests austauschbar.
final linkOpenerProvider = Provider<Future<bool> Function(Uri)>(
  (_) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// Längste eigene Notiz zu einer Frage.
const int maxNoteLength = 500;

/// Lesezeichen einer Frage: setzt sie auf die Merkliste oder nimmt sie
/// wieder herunter.
class BookmarkButton extends ConsumerWidget {
  const BookmarkButton({super.key, required this.questionId});
  final String questionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final marked = ref.watch(
      appStoreProvider.select((d) => d.bookmarks.contains(questionId)),
    );
    return IconButton(
      tooltip: marked ? context.l10n.bookmarkRemove : context.l10n.bookmarkAdd,
      isSelected: marked,
      icon: Icon(
        Icons.bookmark_outline_rounded,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      selectedIcon: Icon(
        Icons.bookmark_rounded,
        color: theme.colorScheme.primary,
      ),
      onPressed: () {
        HapticFeedback.selectionClick();
        ref
            .read(appStoreProvider.notifier)
            .setBookmark(questionId, marked: !marked);
      },
    );
  }
}

enum _MenuAction { note, sheet, mistake, report }

/// Menü mit allem, was man mit einer Frage tun kann: Notiz, Spickzettel des
/// Themas, Fehlerliste und Melden.
class QuestionMenuButton extends ConsumerWidget {
  const QuestionMenuButton({
    super.key,
    required this.question,
    this.showSheet = true,
    this.showMistakeToggle = false,
  });

  final Question question;

  /// Ob der Spickzettel des Themas angeboten wird. In der Themenansicht
  /// steht er schon auf der Seite.
  final bool showSheet;

  /// Ob die Frage von Hand auf die Fehlerliste gesetzt werden kann.
  final bool showMistakeToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final content = ref.watch(contentProvider);
    final hasNote = ref.watch(
      appStoreProvider.select((d) => d.notes.containsKey(question.id)),
    );
    final listed = ref.watch(
      appStoreProvider.select((d) => d.mistakes.containsKey(question.id)),
    );
    final topic = content.topicOf(question);

    PopupMenuItem<_MenuAction> item(
      _MenuAction action,
      IconData icon,
      String label,
    ) => PopupMenuItem(
      value: action,
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Flexible(child: Text(label)),
        ],
      ),
    );

    return PopupMenuButton<_MenuAction>(
      tooltip: l10n.questionMenu,
      icon: Icon(
        Icons.more_vert_rounded,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      onSelected: (action) {
        switch (action) {
          case _MenuAction.note:
            showNoteEditor(context, question);
          case _MenuAction.sheet:
            showCheatSheet(
              context,
              topic: topic,
              color: AppColors.subject(context, question.subjectId),
            );
          case _MenuAction.mistake:
            ref
                .read(appStoreProvider.notifier)
                .setMistake(question.id, listed: !listed);
            _toast(context, listed ? l10n.mistakeRemoved : l10n.mistakeAdded);
          case _MenuAction.report:
            reportQuestion(context, ref, question);
        }
      },
      itemBuilder: (context) => [
        item(
          _MenuAction.note,
          hasNote ? Icons.edit_note_rounded : Icons.note_add_outlined,
          hasNote ? l10n.noteEdit : l10n.noteAdd,
        ),
        if (showSheet && topic.hasCheatSheet)
          item(
            _MenuAction.sheet,
            Icons.sticky_note_2_outlined,
            l10n.cheatSheetOpen,
          ),
        if (showMistakeToggle)
          item(
            _MenuAction.mistake,
            listed ? Icons.playlist_remove_rounded : Icons.playlist_add_rounded,
            listed ? l10n.removeFromMistakes : l10n.addToMistakes,
          ),
        item(_MenuAction.report, Icons.flag_outlined, l10n.reportQuestion),
      ],
    );
  }
}

void _toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        margin: AppSpace.snackAboveButton,
        duration: const Duration(seconds: 2),
        content: Text(text),
      ),
    );
}

/// Öffnet ein vorausgefülltes GitHub-Issue zur Frage. Lässt sich die Seite
/// nicht öffnen, landet die Adresse in der Zwischenablage.
Future<void> reportQuestion(
  BuildContext context,
  WidgetRef ref,
  Question question,
) async {
  final uri = reportIssueUri(ref.read(contentProvider), question);
  final open = ref.read(linkOpenerProvider);
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  var opened = false;
  try {
    opened = await open(uri);
  } on Object {
    opened = false;
  }
  if (opened) return;
  await Clipboard.setData(ClipboardData(text: uri.toString()));
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        margin: AppSpace.snackAboveButton,
        content: Text(l10n.reportLinkCopied),
      ),
    );
}

/// Zeigt den Spickzettel eines Themas als Blatt von unten.
void showCheatSheet(
  BuildContext context, {
  required Topic topic,
  required Color color,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (context) {
      final theme = Theme.of(context);
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
          children: [
            Text(context.l10n.cheatSheet, style: theme.textTheme.bodySmall),
            const SizedBox(height: 2),
            Text(topic.title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            CheatSheetView(topic: topic, color: color),
          ],
        ),
      );
    },
  );
}

/// Öffnet das Eingabefeld für die eigene Notiz zu einer Frage.
void showNoteEditor(BuildContext context, Question question) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (context) => _NoteEditor(question: question),
  );
}

class _NoteEditor extends ConsumerStatefulWidget {
  const _NoteEditor({required this.question});
  final Question question;

  @override
  ConsumerState<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends ConsumerState<_NoteEditor> {
  late final String _initial =
      ref.read(appStoreProvider).notes[widget.question.id] ?? '';
  late final TextEditingController _controller = TextEditingController(
    text: _initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save(String text) {
    ref.read(appStoreProvider.notifier).setNote(widget.question.id, text);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      // Das Blatt rückt mit der Tastatur nach oben.
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.noteTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            plainFirstLine(widget.question.text),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 3,
            maxLines: 8,
            maxLength: maxNoteLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l10n.noteHint,
              filled: true,
              fillColor: theme.colorScheme.onSurface.withValues(alpha: 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpace.radiusSmall),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Bricht bei großer Schrift um, statt über den Rand zu laufen.
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              if (_initial.isNotEmpty)
                TextButton(
                  onPressed: () => _save(''),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.errorOf(context),
                  ),
                  child: Text(l10n.noteDelete),
                ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
              AppButton(
                label: l10n.save,
                expand: false,
                onPressed: () => _save(_controller.text),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Die eigene Notiz zu einer Frage. Ohne Notiz bleibt der Platz leer. Ein
/// Tipp öffnet sie zum Bearbeiten.
class NoteCard extends ConsumerWidget {
  const NoteCard({super.key, required this.question, this.padding});
  final Question question;

  /// Abstand um die Karte, nur wenn es eine Notiz gibt.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final note = ref.watch(
      appStoreProvider.select((d) => d.notes[question.id]),
    );
    if (note == null) return const SizedBox.shrink();
    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: Pressable(
        scale: 0.99,
        semanticLabel: context.l10n.noteEdit,
        onTap: () => showNoteEditor(context, question),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.learning.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppSpace.radiusSmall),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.edit_note_rounded,
                size: 20,
                color: AppColors.learning,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.noteTitle,
                      style: theme.textTheme.labelSmall,
                    ),
                    const SizedBox(height: 3),
                    Text(note, style: theme.textTheme.bodyMedium),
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
