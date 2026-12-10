import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/backup.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../l10n/l10n.dart';

/// Datensicherung: Export als Text in die Zwischenablage und Import durch
/// Einfügen. Kommt ohne Dateizugriff aus und funktioniert deshalb im
/// Browser und auf Android gleich.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _notify(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _export() async {
    final text = encodeBackup(
      ref.read(appStoreProvider),
      ref.read(clockProvider)(),
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      _notify(context.l10n.backupCopied);
    }
  }

  Future<void> _paste() async {
    final clip = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = clip?.text ?? '';
    if (text.isEmpty) {
      setState(() => _error = context.l10n.clipboardEmpty);
      return;
    }
    setState(() {
      _controller.text = text;
      _error = null;
    });
  }

  Future<void> _import() async {
    final Backup backup;
    try {
      backup = decodeBackup(_controller.text);
    } on BackupFormatException catch (e) {
      setState(() => _error = e.error.message(context.l10n));
      return;
    }
    setState(() => _error = null);
    final data = backup.data;
    final at = backup.exportedAt;
    final body = at == null
        ? context.l10n.backupRestoreBody(
            cards: data.cards.length,
            exams: data.exams.length,
            days: data.days.length,
          )
        : context.l10n.backupRestoreBodyDated(
            date: formatDate(context, at),
            cards: data.cards.length,
            exams: data.exams.length,
            days: data.days.length,
          );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.backupRestoreTitle),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.replace),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    ref.read(appStoreProvider.notifier).replaceData(data);
    _controller.clear();
    _notify(context.l10n.backupRestored);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = ref.watch(appStoreProvider);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.back,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(context.l10n.backupTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.page, 4, AppSpace.page, 32),
        children: [
          Text(
            context.l10n.backupIntro,
            style: theme.textTheme.bodyMedium!.copyWith(color: muted),
          ),
          SectionTitle(context.l10n.exportTitle),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.backupSummary(
                    cards: data.cards.length,
                    exams: data.exams.length,
                    days: data.days.length,
                  ),
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.backupExportHint,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                AppButton(
                  label: context.l10n.backupCopy,
                  icon: Icons.copy_rounded,
                  onPressed: _export,
                ),
              ],
            ),
          ),
          SectionTitle(context.l10n.importTitle),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _controller,
                  minLines: 3,
                  maxLines: 5,
                  autocorrect: false,
                  enableSuggestions: false,
                  style: theme.textTheme.bodySmall,
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                  decoration: InputDecoration(
                    hintText: context.l10n.backupPasteHint,
                    errorText: _error,
                    errorMaxLines: 3,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpace.radiusSmall),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: context.l10n.paste,
                  icon: Icons.content_paste_rounded,
                  kind: ButtonKind.outline,
                  onPressed: _paste,
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: context.l10n.backupRestore,
                  icon: Icons.restore_rounded,
                  onPressed: _import,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
