import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../l10n/l10n.dart';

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
      helpText: context.l10n.examDate,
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
          SnackBar(content: Text(context.l10n.notificationsBlockedLater)),
        );
        return;
      }
    }
    setState(() => _reminder = enable);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      helpText: context.l10n.reminderTime,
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
    final time = formatTime(context, _time.hour, _time.minute);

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
                  Text(
                    context.l10n.welcome,
                    style: theme.textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.welcomeIntro,
                    style: theme.textTheme.bodyLarge!.copyWith(color: muted),
                  ),
                  SectionTitle(context.l10n.examDate),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: row(
                      icon: Icons.event_rounded,
                      title: date == null
                          ? context.l10n.setDate
                          : formatDate(context, date),
                      subtitle: context.l10n.welcomeExamSubtitle,
                      onTap: _pickDate,
                    ),
                  ),
                  SectionTitle(context.l10n.reminder),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        row(
                          icon: Icons.notifications_rounded,
                          title: context.l10n.remindDaily,
                          subtitle: reminders.supported
                              ? context.l10n.welcomeReminderSubtitle
                              : context.l10n.notAvailableOnDevice,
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
                            title: context.l10n.time,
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
                label: context.l10n.getStarted,
                onPressed: () => _finish(keep: true),
              ),
            ),
            TextButton(
              onPressed: () => _finish(keep: false),
              child: Text(context.l10n.skip),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
