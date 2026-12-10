import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_data.dart';
import '../services/sound_service.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(appStoreProvider.select((d) => d.settings));
    final store = ref.read(appStoreProvider.notifier);
    final reminders = ref.watch(reminderServiceProvider);
    final examDate = settings.examDate;

    Future<void> toggleReminder(bool enable) async {
      if (enable) {
        final granted = await reminders.requestPermission();
        if (!granted) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Benachrichtigungen sind für FIAE Trainer gesperrt. Erlaube sie in den Systemeinstellungen.',
                ),
              ),
            );
          }
          return;
        }
      }
      store.updateSettings(settings.copyWith(reminderEnabled: enable));
    }

    Future<void> pickTime() async {
      final picked = await showTimePicker(
        context: context,
        helpText: 'Uhrzeit der Erinnerung',
        initialTime: TimeOfDay(
          hour: settings.reminderHour,
          minute: settings.reminderMinute,
        ),
      );
      if (picked != null) {
        store.updateSettings(
          settings.copyWith(
            reminderHour: picked.hour,
            reminderMinute: picked.minute,
          ),
        );
      }
    }

    Future<void> pickExamDate() async {
      final now = ref.read(clockProvider)();
      final today = DateTime(now.year, now.month, now.day);
      final picked = await showDatePicker(
        context: context,
        helpText: 'Prüfungstermin',
        initialDate: examDate != null && !examDate.isBefore(today)
            ? examDate
            : today,
        firstDate: today,
        lastDate: DateTime(today.year + 4, 12, 31),
      );
      if (picked != null) {
        store.updateSettings(settings.copyWith(examDate: () => picked));
      }
    }

    Future<void> confirmReset() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Fortschritt zurücksetzen?'),
          content: const Text(
            'Lernstände, Streak, Statistik und Testergebnisse werden gelöscht. Das lässt sich nicht rückgängig machen.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Abbrechen'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                'Zurücksetzen',
                style: TextStyle(color: AppColors.errorOf(context)),
              ),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        store.resetProgress();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Fortschritt zurückgesetzt')),
          );
        }
      }
    }

    final time =
        '${settings.reminderHour.toString().padLeft(2, '0')}:${settings.reminderMinute.toString().padLeft(2, '0')} Uhr';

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
            Text('Einstellungen', style: theme.textTheme.headlineMedium),
            const _GroupTitle('Lernen'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Row(
                    icon: Icons.event_rounded,
                    title: 'Prüfungstermin',
                    subtitle: examDate == null
                        ? 'Nicht festgelegt'
                        : '${examDate.day.toString().padLeft(2, '0')}.${examDate.month.toString().padLeft(2, '0')}.${examDate.year}',
                    onTap: pickExamDate,
                    trailing: examDate == null
                        ? null
                        : IconButton(
                            tooltip: 'Prüfungstermin entfernen',
                            icon: const Icon(Icons.close_rounded, size: 20),
                            onPressed: () => store.updateSettings(
                              settings.copyWith(examDate: () => null),
                            ),
                          ),
                  ),
                  const Divider(indent: 62),
                  _Row(
                    icon: Icons.fiber_new_rounded,
                    title: 'Neue Fragen pro Tag',
                    subtitle: 'Im Modus „Heute fällig“',
                    trailing: _Stepper(
                      value: settings.newPerDay,
                      onChanged: (v) =>
                          store.updateSettings(settings.copyWith(newPerDay: v)),
                    ),
                  ),
                ],
              ),
            ),
            const _GroupTitle('Erinnerung'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Row(
                    icon: Icons.notifications_rounded,
                    title: 'Lern-Erinnerung',
                    subtitle: reminders.supported
                        ? 'Täglich, solange das Tagesziel offen ist'
                        : 'Auf diesem Gerät nicht verfügbar',
                    trailing: Switch(
                      value: settings.reminderEnabled && reminders.supported,
                      onChanged: reminders.supported ? toggleReminder : null,
                    ),
                  ),
                  AnimatedSize(
                    duration: AppMotion.medium,
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: settings.reminderEnabled && reminders.supported
                        ? Column(
                            children: [
                              const Divider(indent: 62),
                              _Row(
                                icon: Icons.schedule_rounded,
                                title: 'Uhrzeit',
                                subtitle: time,
                                onTap: pickTime,
                              ),
                            ],
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
            const _GroupTitle('Töne'),
            AppCard(
              padding: EdgeInsets.zero,
              child: _Row(
                icon: Icons.volume_up_rounded,
                title: 'Töne',
                subtitle: 'Beim Antworten und am Ende einer Runde',
                trailing: Switch(
                  value: settings.soundEnabled,
                  onChanged: (on) {
                    store.updateSettings(settings.copyWith(soundEnabled: on));
                    if (on) store.playSound(UiSound.correct);
                  },
                ),
              ),
            ),
            const _GroupTitle('Darstellung'),
            AppCard(
              padding: const EdgeInsets.all(6),
              child: _ThemeSwitch(
                mode: settings.themeMode,
                onChanged: (mode) =>
                    store.updateSettings(settings.copyWith(themeMode: mode)),
              ),
            ),
            const _GroupTitle('Daten'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Row(
                    icon: Icons.save_alt_rounded,
                    title: 'Datensicherung',
                    subtitle: 'Fortschritt exportieren oder importieren',
                    onTap: () => context.push('/backup'),
                  ),
                  const Divider(indent: 62),
                  _Row(
                    icon: Icons.restart_alt_rounded,
                    title: 'Fortschritt zurücksetzen',
                    subtitle: 'Löscht Lernstände, Statistik und Testergebnisse',
                    color: AppColors.errorOf(context),
                    onTap: confirmReset,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'FIAE Trainer ist ein privates Lernprojekt und steht in keiner Verbindung zur IHK. '
              'Alle Daten bleiben auf diesem Gerät. Die Fragen sind selbst geschrieben und fachlich noch nicht gegengelesen.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 10, left: 4),
    child: Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall!
          .copyWith(letterSpacing: 0.8),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? theme.colorScheme.primary;
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          IconBadge(icon: icon, color: accent, size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall!.copyWith(
                    fontSize: 15,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          if (trailing != null)
            trailing!
          else if (onTap != null)
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
        ],
      ),
    );
    return onTap == null
        ? row
        : Pressable(onTap: onTap, scale: 0.99, child: row);
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  static const _min = 5;
  static const _max = 30;
  static const _step = 5;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget button(IconData icon, String label, int? next) => IconButton(
      tooltip: label,
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, size: 22),
      onPressed: next == null ? null : () => onChanged(next),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(
          Icons.remove_circle_outline_rounded,
          'Weniger',
          value > _min ? value - _step : null,
        ),
        SizedBox(
          width: 26,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ),
        button(
          Icons.add_circle_outline_rounded,
          'Mehr',
          value < _max ? value + _step : null,
        ),
      ],
    );
  }
}

/// Auswahl des Designs. Die Markierung gleitet zur gewählten Option,
/// statt zu springen.
class _ThemeSwitch extends StatelessWidget {
  const _ThemeSwitch({required this.mode, required this.onChanged});
  final AppThemeMode mode;
  final ValueChanged<AppThemeMode> onChanged;

  static const _options = [
    (AppThemeMode.system, 'System', Icons.brightness_auto_rounded),
    (AppThemeMode.light, 'Hell', Icons.light_mode_rounded),
    (AppThemeMode.dark, 'Dunkel', Icons.dark_mode_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final index = _options.indexWhere((o) => o.$1 == mode);
    return SizedBox(
      height: 64,
      child: Stack(
        children: [
          AnimatedAlign(
            // -1 ist ganz links, 0 die Mitte, 1 ganz rechts.
            alignment: Alignment(index - 1.0, 0),
            duration: AppMotion.medium,
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 1 / _options.length,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (value, label, icon) in _options)
                Expanded(
                  child: _Segment(
                    label: label,
                    icon: icon,
                    selected: value == mode,
                    onTap: () => onChanged(value),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Design $label',
      child: Center(
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: color),
          duration: AppMotion.medium,
          builder: (context, value, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: value),
              const SizedBox(height: 4),
              Text(
                label,
                style: theme.textTheme.labelMedium!.copyWith(
                  color: value,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
