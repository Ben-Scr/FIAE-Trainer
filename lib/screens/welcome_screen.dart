import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Ersteinrichtung beim allerersten Start: Prüfungstermin und Erinnerung.
/// Beides ist freiwillig und lässt sich später in den Einstellungen ändern.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  DateTime? _examDate;
  bool _reminder = false;
  TimeOfDay _time = const TimeOfDay(hour: 18, minute: 0);

  Future<void> _pickDate() async {
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      helpText: 'Prüfungstermin',
      initialDate: _examDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 4, 12, 31),
    );
    if (picked != null) setState(() => _examDate = picked);
  }

  Future<void> _toggleReminder(bool enable) async {
    if (enable) {
      final granted = await ref
          .read(reminderServiceProvider)
          .requestPermission();
      if (!mounted) return;
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Benachrichtigungen sind gesperrt. Du kannst sie später in den '
              'Systemeinstellungen erlauben.',
            ),
          ),
        );
        return;
      }
    }
    setState(() => _reminder = enable);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      helpText: 'Uhrzeit der Erinnerung',
      initialTime: _time,
    );
    if (picked != null) setState(() => _time = picked);
  }

  void _finish({required bool keep}) {
    final store = ref.read(appStoreProvider.notifier);
    final settings = ref.read(appStoreProvider).settings;
    store.updateSettings(
      keep
          ? settings.copyWith(
              onboarded: true,
              examDate: () => _examDate,
              reminderEnabled: _reminder,
              reminderHour: _time.hour,
              reminderMinute: _time.minute,
            )
          : settings.copyWith(onboarded: true),
    );
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final reminders = ref.watch(reminderServiceProvider);
    final date = _examDate;
    final time =
        '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')} Uhr';

    Widget row({
      required IconData icon,
      required String title,
      required String subtitle,
      Widget? trailing,
      VoidCallback? onTap,
    }) => Pressable(
      onTap: onTap,
      scale: 0.99,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(subtitle, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            trailing ?? Icon(Icons.chevron_right_rounded, color: muted),
          ],
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.page,
                  40,
                  AppSpace.page,
                  16,
                ),
                children: [
                  Text('Willkommen', style: theme.textTheme.headlineLarge),
                  const SizedBox(height: 8),
                  Text(
                    'FIAE Trainer fragt dich jeden Tag ein paar Minuten ab und '
                    'wiederholt, was noch nicht sitzt. Zwei Angaben helfen '
                    'dabei. Beide sind freiwillig.',
                    style: theme.textTheme.bodyLarge!.copyWith(color: muted),
                  ),
                  const SectionTitle('Prüfungstermin'),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: row(
                      icon: Icons.event_rounded,
                      title: date == null
                          ? 'Termin festlegen'
                          : '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}',
                      subtitle: 'Wiederholungen werden bis dahin eingeplant',
                      onTap: _pickDate,
                    ),
                  ),
                  const SectionTitle('Erinnerung'),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        row(
                          icon: Icons.notifications_rounded,
                          title: 'Täglich erinnern',
                          subtitle: reminders.supported
                              ? 'Nur solange das Tagesziel offen ist'
                              : 'Auf diesem Gerät nicht verfügbar',
                          trailing: Switch(
                            value: _reminder && reminders.supported,
                            onChanged: reminders.supported
                                ? _toggleReminder
                                : null,
                          ),
                        ),
                        if (_reminder && reminders.supported) ...[
                          const Divider(indent: 54),
                          row(
                            icon: Icons.schedule_rounded,
                            title: 'Uhrzeit',
                            subtitle: time,
                            onTap: _pickTime,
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
                8,
              ),
              child: AppButton(
                label: 'Loslegen',
                onPressed: () => _finish(keep: true),
              ),
            ),
            TextButton(
              onPressed: () => _finish(keep: false),
              child: const Text('Überspringen'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
