import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/l10n.dart';
import 'logic/session.dart';
import 'models/app_data.dart';
import 'screens/backup_screen.dart';
import 'screens/bookmarks_screen.dart';
import 'screens/exam_history_screen.dart';
import 'screens/exam_screens.dart';
import 'screens/home_screen.dart';
import 'screens/mistakes_screen.dart';
import 'screens/readiness_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/study_screen.dart';
import 'screens/topics_screen.dart';
import 'screens/welcome_screen.dart';
import 'state/app_store.dart';
import 'theme/app_theme.dart';

/// [needsWelcome] meldet, ob die Ersteinrichtung noch aussteht. Solange das
/// so ist, führt jeder Weg auf die Begrüßungsseite.
GoRouter buildRouter({bool Function()? needsWelcome}) => GoRouter(
  initialLocation: '/home',
  redirect: (_, state) {
    final welcome = needsWelcome?.call() ?? false;
    final onWelcome = state.matchedLocation == '/welcome';
    if (welcome && !onWelcome) return '/welcome';
    if (!welcome && onWelcome) return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
    StatefulShellRoute(
      builder: (context, state, shell) => _Shell(shell: shell),
      // Die Tabs liegen nebeneinander in einer PageView, damit man mit dem
      // Finger zwischen ihnen wischen kann.
      navigatorContainerBuilder: (context, shell, children) =>
          _SwipeTabs(shell: shell, children: children),
      branches: [
        StatefulShellBranch(
          preload: true,
          routes: [
            GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          preload: true,
          routes: [
            GoRoute(path: '/topics', builder: (_, _) => const TopicsScreen()),
          ],
        ),
        StatefulShellBranch(
          preload: true,
          routes: [
            GoRoute(path: '/stats', builder: (_, _) => const StatsScreen()),
          ],
        ),
        StatefulShellBranch(
          preload: true,
          routes: [
            GoRoute(
              path: '/settings',
              builder: (_, _) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/subject/:id',
      builder: (_, state) =>
          SubjectScreen(subjectId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/study',
      // Nach einem Neuladen im Browser fehlt der Umfang, dann geht es
      // zurück zur Startseite.
      redirect: (_, state) => state.extra is Scope ? null : '/home',
      builder: (_, state) => StudyScreen(scope: state.extra! as Scope),
    ),
    GoRoute(
      path: '/topic/:subject/:category/:topic',
      builder: (_, state) => TopicScreen(
        subjectId: state.pathParameters['subject']!,
        categoryId: state.pathParameters['category']!,
        topicId: state.pathParameters['topic']!,
      ),
    ),
    GoRoute(path: '/mistakes', builder: (_, _) => const MistakesScreen()),
    GoRoute(path: '/bookmarks', builder: (_, _) => const BookmarksScreen()),
    GoRoute(path: '/backup', builder: (_, _) => const BackupScreen()),
    GoRoute(path: '/readiness', builder: (_, _) => const ReadinessScreen()),
    GoRoute(path: '/exam', builder: (_, _) => const ExamSetupScreen()),
    GoRoute(
      path: '/exam/history',
      builder: (_, _) => const ExamHistoryScreen(),
    ),
    GoRoute(
      path: '/exam/run',
      redirect: (_, state) => state.extra is ExamConfig ? null : '/exam',
      builder: (_, state) => ExamRunScreen(config: state.extra! as ExamConfig),
    ),
    GoRoute(
      path: '/exam/result/:id',
      builder: (_, state) =>
          ExamResultScreen(examId: state.pathParameters['id']!),
    ),
  ],
);

class FiaeTrainerApp extends ConsumerStatefulWidget {
  const FiaeTrainerApp({super.key});

  @override
  ConsumerState<FiaeTrainerApp> createState() => _FiaeTrainerAppState();
}

class _FiaeTrainerAppState extends ConsumerState<FiaeTrainerApp> {
  late final GoRouter _router = buildRouter(
    needsWelcome: () => !ref.read(appStoreProvider).settings.onboarded,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(
      appStoreProvider.select((d) => d.settings.themeMode),
    );
    final language = ref.watch(
      appStoreProvider.select((d) => d.settings.language),
    );
    return MaterialApp.router(
      title: 'FIAE Trainer',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: switch (mode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      // Ohne feste Wahl folgt die App dem System; wird dessen Sprache nicht
      // unterstützt, gilt die erste der Liste, also Deutsch.
      locale: localeOf(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
    );
  }
}

class _Shell extends StatefulWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  /// Steuert die Seiten der Tabs; die Leiste liest daran ab, wie weit
  /// gerade zwischen zwei Tabs gewischt ist.
  late final PageController _pages = PageController(
    initialPage: widget.shell.currentIndex,
  );

  final _barKey = GlobalKey();
  final _iconKeys = [for (var i = 0; i < _tabs.length; i++) GlobalKey()];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shell = widget.shell;
    final l10n = context.l10n;
    final labels = [
      l10n.tabHome,
      l10n.tabTopics,
      l10n.tabStats,
      l10n.tabSettings,
    ];
    return _TabPager(
      controller: _pages,
      child: Scaffold(
        body: shell,
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.navigationBarTheme.backgroundColor,
            border: Border(
              top: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Stack(
            key: _barKey,
            children: [
              // Die Markierung zeichnet die App selbst, damit sie beim
              // Wischen stufenlos mit dem Finger mitwandert.
              Positioned.fill(
                child: CustomPaint(
                  painter: _TabIndicatorPainter(
                    pages: _pages,
                    fallbackPage: shell.currentIndex,
                    barKey: _barKey,
                    iconKeys: _iconKeys,
                    color:
                        theme.navigationBarTheme.indicatorColor ??
                        theme.colorScheme.secondaryContainer,
                  ),
                ),
              ),
              NavigationBar(
                backgroundColor: Colors.transparent,
                indicatorColor: Colors.transparent,
                selectedIndex: shell.currentIndex,
                onDestinationSelected: (index) => shell.goBranch(
                  index,
                  initialLocation: index == shell.currentIndex,
                ),
                destinations: [
                  for (final (i, tab) in _tabs.indexed)
                    NavigationDestination(
                      icon: Icon(tab.icon, key: _iconKeys[i]),
                      selectedIcon: Icon(tab.selectedIcon, key: _iconKeys[i]),
                      label: labels[i],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Die Beschriftungen kommen aus den Übersetzungen, siehe [_ShellState].
const _tabs = [
  (icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
  (icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book_rounded),
  (icon: Icons.bar_chart_rounded, selectedIcon: Icons.bar_chart_rounded),
  (icon: Icons.settings_outlined, selectedIcon: Icons.settings_rounded),
];

/// Reicht den Seiten-Controller der Tabs von der Hülle an die Tab-Inhalte.
class _TabPager extends InheritedWidget {
  const _TabPager({required this.controller, required super.child});
  final PageController controller;

  static PageController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TabPager>()!.controller;

  @override
  bool updateShouldNotify(_TabPager old) => controller != old.controller;
}

/// Zeichnet die Pille hinter dem Symbol des aktiven Tabs. Ihre Lage folgt
/// der Seitenposition, also auch jedem Zwischenstand beim Wischen.
class _TabIndicatorPainter extends CustomPainter {
  _TabIndicatorPainter({
    required this.pages,
    required this.fallbackPage,
    required this.barKey,
    required this.iconKeys,
    required this.color,
  }) : super(repaint: pages);

  final PageController pages;
  final int fallbackPage;
  final GlobalKey barKey;
  final List<GlobalKey> iconKeys;
  final Color color;

  static const _size = Size(64, 32);

  @override
  void paint(Canvas canvas, Size size) {
    final bar = barKey.currentContext?.findRenderObject();
    Offset? center(int index) {
      final box = iconKeys[index].currentContext?.findRenderObject();
      if (bar == null || box is! RenderBox || !box.hasSize) return null;
      return box.localToGlobal(box.size.center(Offset.zero), ancestor: bar);
    }

    final last = iconKeys.length - 1;
    final page =
        (pages.hasClients && pages.position.haveDimensions
                ? pages.page!
                : fallbackPage.toDouble())
            .clamp(0.0, last.toDouble());
    final from = page.floor();
    final a = center(from);
    final b = center(math.min(from + 1, last));
    if (a == null || b == null) return;

    final t = page - from;
    // Unterwegs streckt sich die Pille leicht, das wirkt lebendiger.
    final width = _size.width + 14 * math.sin(math.pi * t);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.lerp(a, b, t)!,
          width: width,
          height: _size.height,
        ),
        Radius.circular(_size.height / 2),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_TabIndicatorPainter old) =>
      old.pages != pages ||
      old.fallbackPage != fallbackPage ||
      old.color != color;
}

/// Legt die Tab-Inhalte nebeneinander und hält die Seite mit dem gewählten
/// Tab der [shell] in beiden Richtungen synchron: Wischen wechselt den Tab,
/// ein Tipp in der Leiste fährt die Seite an.
class _SwipeTabs extends StatefulWidget {
  const _SwipeTabs({required this.shell, required this.children});
  final StatefulNavigationShell shell;
  final List<Widget> children;

  @override
  State<_SwipeTabs> createState() => _SwipeTabsState();
}

class _SwipeTabsState extends State<_SwipeTabs> {
  late PageController _controller;

  /// Zählt laufende Fahrten nach einem Tipp; währenddessen überfahrene
  /// Seiten dürfen den Tab nicht umstellen.
  int _drives = 0;

  @override
  void initState() {
    super.initState();
    _syncAfterFrame();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller = _TabPager.of(context);
  }

  @override
  void didUpdateWidget(_SwipeTabs old) {
    super.didUpdateWidget(old);
    _syncAfterFrame();
  }

  /// Fährt die Seite des gewählten Tabs an, falls sie nicht schon zu sehen
  /// ist. Maßgeblich ist die tatsächliche Lage der Seiten, nicht ein
  /// gemerkter Stand, denn die Seitenansicht kann neu aufgebaut werden.
  void _syncAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      final target = widget.shell.currentIndex;
      if (_controller.page!.round() == target && _drives == 0) return;
      _drives++;
      _controller
          .animateToPage(
            target,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() => _drives--);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: _controller,
      onPageChanged: (index) {
        if (_drives > 0) return;
        widget.shell.goBranch(index);
      },
      children: [for (final child in widget.children) _KeepAlive(child: child)],
    );
  }
}

/// Hält einen Tab am Leben, solange er aus dem Bild gewischt ist, damit
/// Scrollposition und Zustand erhalten bleiben.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});
  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
