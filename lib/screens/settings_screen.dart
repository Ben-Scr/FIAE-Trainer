import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_data.dart';
import '../services/sound_service.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../l10n/l10n.dart';

/// Ob der Startbildschirm das Hinzufügen des Widgets aus der App anbietet.
final _canPinWidgetProvider = FutureProvider<bool>(
  (ref) => ref.watch(homeWidgetServiceProvider).canPin(),
);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(appStoreProvider.select((d) => d.settings));
    final store = ref.read(appStoreProvider.notifier);
    final reminders = ref.watch(reminderServiceProvider);
    final examDate = settings.examDate;
    final canPinWidget = ref.watch(_canPinWidgetProvider).value ?? false;

    Future<void> toggleReminder(bool enable) async {
      if (enable) {
        final granted = await reminders.requestPermission();
        if (!granted) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.l10n.notificationsBlockedSettings),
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
        helpText: context.l10n.reminderTime,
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
        helpText: context.l10n.examDate,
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
          title: Text(context.l10n.resetTitle),
          content: Text(context.l10n.resetBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                context.l10n.reset,
                style: TextStyle(color: AppColors.errorOf(context)),
              ),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        store.resetProgress();
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(context.l10n.resetDone)));
        }
      }
    }

    final time = formatTime(
      context,
      settings.reminderHour,
      settings.reminderMinute,
    );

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
            Text(
              context.l10n.tabSettings,
              style: theme.textTheme.headlineMedium,
            ),
            _GroupTitle(context.l10n.groupLearning),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Row(
                    icon: Icons.event_rounded,
                    title: context.l10n.examDate,
                    subtitle: examDate == null
                        ? context.l10n.notSet
                        : formatDate(context, examDate),
                    onTap: pickExamDate,
                    trailing: examDate == null
                        ? null
                        : IconButton(
                            tooltip: context.l10n.removeExamDate,
                            icon: const Icon(Icons.close_rounded, size: 20),
                            onPressed: () => store.updateSettings(
                              settings.copyWith(examDate: () => null),
                            ),
                          ),
                  ),
                  const Divider(indent: 62),
                  _Row(
                    icon: Icons.fiber_new_rounded,
                    title: context.l10n.newPerDay,
                    subtitle: context.l10n.newPerDaySubtitle,
                    trailing: _Stepper(
                      value: settings.newPerDay,
                      onChanged: (v) =>
                          store.updateSettings(settings.copyWith(newPerDay: v)),
                    ),
                  ),
                ],
              ),
            ),
            _GroupTitle(context.l10n.reminder),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Row(
                    icon: Icons.notifications_rounded,
                    title: context.l10n.studyReminder,
                    subtitle: reminders.supported
                        ? context.l10n.reminderSubtitle
                        : context.l10n.notAvailableOnDevice,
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
                                title: context.l10n.time,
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
            _GroupTitle(context.l10n.sounds),
            AppCard(
              padding: EdgeInsets.zero,
              child: _Row(
                icon: Icons.volume_up_rounded,
                title: context.l10n.sounds,
                subtitle: context.l10n.soundsSubtitle,
                trailing: Switch(
                  value: settings.soundEnabled,
                  onChanged: (on) {
                    store.updateSettings(settings.copyWith(soundEnabled: on));
                    if (on) store.playSound(UiSound.correct);
                  },
                ),
              ),
            ),
            _GroupTitle(context.l10n.appearance),
            AppCard(
              padding: const EdgeInsets.all(6),
              child: _ThemeSwitch(
                mode: settings.themeMode,
                onChanged: (mode) =>
                    store.updateSettings(settings.copyWith(themeMode: mode)),
              ),
            ),
            _GroupTitle(context.l10n.language),
            _LanguageDropdown(
              value: settings.language,
              onChanged: (language) =>
                  store.updateSettings(settings.copyWith(language: language)),
            ),
            _GroupTitle(context.l10n.data),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  if (canPinWidget) ...[
                    _Row(
                      icon: Icons.widgets_outlined,
                      title: context.l10n.widgetAddTitle,
                      subtitle: context.l10n.widgetAddSubtitle,
                      onTap: ref.read(homeWidgetServiceProvider).requestPin,
                    ),
                    const Divider(indent: 62),
                  ],
                  _Row(
                    icon: Icons.save_alt_rounded,
                    title: context.l10n.backupTitle,
                    subtitle: context.l10n.backupSubtitle,
                    onTap: () => context.push('/backup'),
                  ),
                  const Divider(indent: 62),
                  _Row(
                    icon: Icons.restart_alt_rounded,
                    title: context.l10n.resetProgress,
                    subtitle: context.l10n.resetSubtitle,
                    color: AppColors.errorOf(context),
                    onTap: confirmReset,
                  ),
                ],
              ),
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
          context.l10n.less,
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
          context.l10n.more,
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
    (AppThemeMode.system, Icons.brightness_auto_rounded),
    (AppThemeMode.light, Icons.light_mode_rounded),
    (AppThemeMode.dark, Icons.dark_mode_rounded),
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
              for (final (value, icon) in _options)
                Expanded(
                  child: _Segment(
                    label: switch (value) {
                      AppThemeMode.system => context.l10n.themeSystem,
                      AppThemeMode.light => context.l10n.themeLight,
                      AppThemeMode.dark => context.l10n.themeDark,
                    },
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
      semanticLabel: context.l10n.themeSemantic(label: label),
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

/// Auswahl der Sprache als Dropdown: Flagge, Name und ein Pfeil. Ein Tipp
/// klappt die Liste der Sprachen direkt unter dem Feld auf.
class _LanguageDropdown extends StatelessWidget {
  const _LanguageDropdown({required this.value, required this.onChanged});
  final AppLanguage value;
  final ValueChanged<AppLanguage> onChanged;

  static String _name(BuildContext context, AppLanguage language) =>
      switch (language) {
        AppLanguage.system => context.l10n.languageSystem,
        AppLanguage.de => 'Deutsch',
        AppLanguage.en => 'English',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget entry(AppLanguage language) => Row(
      children: [
        _Flag(language),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            _name(context, language),
            style: theme.textTheme.titleSmall!.copyWith(fontSize: 15),
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) => PopupMenuButton<AppLanguage>(
        tooltip: context.l10n.language,
        initialValue: value,
        onSelected: onChanged,
        position: PopupMenuPosition.under,
        // Im Navigator des Tabs geöffnet, würde das Menü die Tab-Seiten
        // verschieben.
        useRootNavigator: true,
        offset: const Offset(0, 6),
        // Die Liste ist so breit wie das Feld.
        constraints: BoxConstraints.tightFor(width: constraints.maxWidth),
        menuPadding: const EdgeInsets.symmetric(vertical: 6),
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpace.radius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        itemBuilder: (context) => [
          for (final language in AppLanguage.values)
            _LanguageMenuItem(
              value: language,
              selected: language == value,
              child: entry(language),
            ),
        ],
        child: AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          borderColor: scheme.outlineVariant,
          child: Row(
            children: [
              Expanded(child: entry(value)),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Eintrag der Sprachliste: abgerundet und mit Abstand zum Rand des Menüs,
/// passend zu den Karten. Der gewählte Eintrag ist abgehakt und hinterlegt.
class _LanguageMenuItem extends PopupMenuEntry<AppLanguage> {
  const _LanguageMenuItem({
    required this.value,
    required this.selected,
    required this.child,
  });
  final AppLanguage value;
  final bool selected;
  final Widget child;

  @override
  double get height => 50;

  // Das Menü hinterlegt den Eintrag, der den gewählten Wert vertritt, über
  // die volle Breite und eckig. Die Markierung zeichnet der Eintrag deshalb
  // selbst, abgerundet wie die Fläche beim Antippen.
  @override
  bool represents(AppLanguage? value) => false;

  @override
  State<_LanguageMenuItem> createState() => _LanguageMenuItemState();
}

class _LanguageMenuItemState extends State<_LanguageMenuItem> {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppSpace.radiusSmall);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: widget.selected
            ? scheme.primary.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => Navigator.pop(context, widget.value),
          child: Container(
            constraints: const BoxConstraints(minHeight: 46),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Expanded(child: widget.child),
                if (widget.selected)
                  Icon(Icons.check_rounded, size: 20, color: scheme.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Runde Flagge einer Sprache. Für die Systemsprache steht eine Weltkugel.
class _Flag extends StatelessWidget {
  const _Flag(this.language);
  final AppLanguage language;

  static const double _size = 26;

  @override
  Widget build(BuildContext context) {
    if (language == AppLanguage.system) {
      return Icon(
        Icons.language_rounded,
        size: _size,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      );
    }
    return ClipOval(
      child: CustomPaint(
        size: const Size.square(_size),
        painter: _FlagPainter(language),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter(this.language);
  final AppLanguage language;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (language == AppLanguage.de) {
      const colors = [Color(0xFF000000), Color(0xFFDD0000), Color(0xFFFFCE00)];
      final stripe = size.height / 3;
      for (final (i, color) in colors.indexed) {
        canvas.drawRect(
          Rect.fromLTWH(0, i * stripe, size.width, stripe + 0.5),
          Paint()..color = color,
        );
      }
      return;
    }

    // Union Jack, vereinfacht: blauer Grund, Diagonalen und Kreuz jeweils
    // weiß unterlegt und rot belegt.
    const blue = Color(0xFF012169);
    const red = Color(0xFFC8102E);
    const white = Color(0xFFFFFFFF);
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..strokeWidth = size.width * width;

    canvas.drawRect(rect, Paint()..color = blue);
    for (final (color, width) in [(white, 0.2), (red, 0.08)]) {
      canvas
        ..drawLine(rect.topLeft, rect.bottomRight, line(color, width))
        ..drawLine(rect.topRight, rect.bottomLeft, line(color, width));
    }
    for (final (color, width) in [(white, 0.32), (red, 0.18)]) {
      canvas
        ..drawLine(rect.centerLeft, rect.centerRight, line(color, width))
        ..drawLine(rect.topCenter, rect.bottomCenter, line(color, width));
    }
  }

  @override
  bool shouldRepaint(_FlagPainter old) => old.language != language;
}
