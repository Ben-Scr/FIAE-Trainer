import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'logic/session.dart';
import 'models/app_data.dart';
import 'screens/backup_screen.dart';
import 'screens/exam_history_screen.dart';
import 'screens/exam_screens.dart';
import 'screens/home_screen.dart';
import 'screens/mistakes_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/study_screen.dart';
import 'screens/topics_screen.dart';
import 'screens/welcome_screen.dart';
import 'state/app_store.dart';
import 'theme/app_theme.dart';
import 'widgets/startup_animation.dart';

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
    GoRoute(path: '/backup', builder: (_, _) => const BackupScreen()),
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
    return MaterialApp.router(
      title: 'FIAE Trainer',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      builder: (context, child) => StartupAnimation(child: child!),
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: switch (mode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      locale: const Locale('de'),
      supportedLocales: const [Locale('de')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outlineVariant;
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: outline)),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Start',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'Themen',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_rounded),
              selectedIcon: Icon(Icons.bar_chart_rounded),
              label: 'Statistik',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Einstellungen',
            ),
          ],
        ),
      ),
    );
  }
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
  late int _page = widget.shell.currentIndex;
  late final PageController _controller = PageController(initialPage: _page);

  /// Zählt laufende Fahrten nach einem Tipp; währenddessen überfahrene
  /// Seiten dürfen den Tab nicht umstellen.
  int _drives = 0;

  @override
  void didUpdateWidget(_SwipeTabs old) {
    super.didUpdateWidget(old);
    final target = widget.shell.currentIndex;
    if (target == _page) return;
    _page = target;
    _drives++;
    _controller
        .animateToPage(
          target,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() => _drives--);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: _controller,
      onPageChanged: (index) {
        if (_drives > 0) return;
        _page = index;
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
