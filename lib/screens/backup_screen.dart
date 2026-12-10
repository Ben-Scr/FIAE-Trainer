import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/backup.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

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
      _notify('Sicherung kopiert. Füge sie in eine Notiz oder Mail ein.');
    }
  }

  Future<void> _paste() async {
    final clip = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = clip?.text ?? '';
    if (text.isEmpty) {
      setState(() => _error = 'Die Zwischenablage enthält keinen Text.');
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
    } on FormatException catch (e) {
      setState(() => _error = e.message);
      return;
    }
    setState(() => _error = null);
    final data = backup.data;
    final at = backup.exportedAt;
    final when = at == null
        ? ''
        : ' vom ${at.day.toString().padLeft(2, '0')}.'
              '${at.month.toString().padLeft(2, '0')}.${at.year}';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sicherung einspielen?'),
        content: Text(
          'Die Sicherung$when enthält ${data.cards.length} gelernte Fragen, '
          '${data.exams.length} Testprüfungen und ${data.days.length} '
          'Lerntage.\n\nDeine jetzigen Daten auf diesem Gerät werden damit '
          'ersetzt. Das lässt sich nicht rückgängig machen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Ersetzen'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    ref.read(appStoreProvider.notifier).replaceData(data);
    _controller.clear();
    _notify('Sicherung eingespielt');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = ref.watch(appStoreProvider);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Zurück',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Datensicherung'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.page, 4, AppSpace.page, 32),
        children: [
          Text(
            'Dein Fortschritt liegt nur auf diesem Gerät. Mit einer Sicherung '
            'nimmst du ihn auf ein anderes Gerät oder in den Browser mit.',
            style: theme.textTheme.bodyMedium!.copyWith(color: muted),
          ),
          const SectionTitle('Exportieren'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${data.cards.length} gelernte Fragen · '
                  '${data.exams.length} Testprüfungen · '
                  '${data.days.length} Lerntage',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'Die Sicherung ist ein Text. Er wird in die Zwischenablage '
                  'kopiert; füge ihn in eine Notiz, Datei oder Mail an dich '
                  'selbst ein.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                AppButton(
                  label: 'Sicherung kopieren',
                  icon: Icons.copy_rounded,
                  onPressed: _export,
                ),
              ],
            ),
          ),
          const SectionTitle('Importieren'),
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
                    hintText: 'Text der Sicherung hier einfügen',
                    errorText: _error,
                    errorMaxLines: 3,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpace.radiusSmall),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Aus Zwischenablage einfügen',
                  icon: Icons.content_paste_rounded,
                  kind: ButtonKind.outline,
                  onPressed: _paste,
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Sicherung einspielen',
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
