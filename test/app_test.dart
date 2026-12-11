import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:fiae_trainer/app.dart';
import 'package:fiae_trainer/data/content_loader.dart';
import 'package:fiae_trainer/data/storage.dart';
import 'package:fiae_trainer/l10n/l10n.dart';
import 'package:fiae_trainer/logic/session.dart';
import 'package:fiae_trainer/logic/stats.dart';
import 'package:fiae_trainer/models/app_data.dart';
import 'package:fiae_trainer/screens/home_screen.dart';
import 'package:fiae_trainer/state/app_store.dart';
import 'package:fiae_trainer/theme/app_theme.dart';
import 'package:fiae_trainer/widgets/common.dart';
import 'package:fiae_trainer/models/content.dart';
import 'package:fiae_trainer/widgets/question_widgets.dart';
import 'package:fiae_trainer/widgets/startup_animation.dart';
import 'package:fiae_trainer/widgets/streak_celebration.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final content = parseContent([
    for (final name in subjectFiles)
      File('assets/questions/$name.json').readAsStringSync(),
  ]);

  late MemoryStorage storage;
  late ProviderContainer container;
  var now = DateTime(2026, 12, 10, 15);

  setUp(() {
    now = DateTime(2026, 12, 10, 15);
    storage = MemoryStorage();
    container = ProviderContainer(
      overrides: [
        contentProvider.overrideWithValue(content),
        storageProvider.overrideWithValue(storage),
        clockProvider.overrideWithValue(() => now),
      ],
    );
  });

  tearDown(() => container.dispose());

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FiaeTrainerApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Gibt für die gerade gezeigte Frage irgendeine vollständige Antwort,
  /// passend zu ihrer Art.
  Future<void> answerCurrent(WidgetTester tester) async {
    if (find.byType(AnswerOption).evaluate().isNotEmpty) {
      await tester.tap(find.byType(AnswerOption).first);
    } else if (find.byType(TextField).evaluate().isNotEmpty) {
      await tester.enterText(find.byType(TextField), '1');
    } else {
      // Zuordnung: jedem linken Eintrag der Reihe nach einen rechten geben.
      // Eine Reihenfolge-Frage ist ohne Zutun vollständig.
      for (var k = 0; find.text('Auswählen').evaluate().isNotEmpty; k++) {
        await tester.ensureVisible(find.text('Auswählen').first);
        await tester.tap(find.text('Auswählen').first);
        await tester.pumpAndSettle();
        final option = find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Pressable),
            )
            .at(k);
        await tester.ensureVisible(option);
        await tester.tap(option);
        await tester.pumpAndSettle();
      }
    }
    await tester.pump();
  }

  test('Antworten zählen als Lernzeit und ab zehn Fragen für die Streak', () {
    final store = container.read(appStoreProvider.notifier);
    final q = content.question('ws-bbig-001')!;
    for (var i = 0; i < 9; i++) {
      store.recordAnswer(q, correct: true, seconds: 30);
    }
    // Lernzeit allein reicht nicht, es zählen nur beantwortete Fragen.
    store.addStudyTime(q, 600);
    expect(currentStreak(container.read(appStoreProvider).days, now), 0);
    store.recordAnswer(q, correct: true, seconds: 30);
    final data = container.read(appStoreProvider);
    expect(currentStreak(data.days, now), 1);
    expect(totalsByCategory(data.days)['wiso/ausbildung']!.seconds, 900);
    expect(storage.data.days[dayKey(now)]!.answered, 10);
  });

  test('eine Wiederholung in derselben Sitzung ändert den Lernplan nicht', () {
    final store = container.read(appStoreProvider.notifier);
    final q = content.question('ws-bbig-001')!;
    store.recordAnswer(q, correct: false, seconds: 10, rating: null);
    expect(container.read(appStoreProvider).cards, isEmpty);
  });

  test('Fehlerliste: falsch nimmt auf, zweimal richtig entfernt', () {
    final store = container.read(appStoreProvider.notifier);
    final q = content.question('ws-bbig-001')!;
    Map<String, int> mistakes() => container.read(appStoreProvider).mistakes;

    store.recordAnswer(q, correct: true, seconds: 5);
    expect(mistakes(), isEmpty);
    store.recordAnswer(q, correct: false, seconds: 5);
    expect(mistakes().keys, [q.id]);
    store.recordAnswer(q, correct: true, seconds: 5);
    expect(mistakes().keys, [q.id]);
    // Ein erneuter Fehler setzt den Zähler zurück.
    store.recordAnswer(q, correct: false, seconds: 5);
    store.recordAnswer(q, correct: true, seconds: 5);
    expect(mistakes().keys, [q.id]);
    store.recordAnswer(q, correct: true, seconds: 5);
    expect(mistakes(), isEmpty);
  });

  test('Fehlerliste übersteht Speichern und liefert ihre eigene Sitzung', () {
    final store = container.read(appStoreProvider.notifier);
    final a = content.question('ws-bbig-001')!;
    final b = content.question('ap1-osi-001')!;
    store.recordAnswer(a, correct: false, seconds: 5);
    store.recordAnswer(b, correct: false, seconds: 5);
    final data = container.read(appStoreProvider);

    final restored = AppData.fromJson(
      jsonDecode(jsonEncode(data.toJson())) as Map<String, dynamic>,
    );
    expect(restored.mistakes, data.mistakes);

    final session = buildSession(
      content: content,
      data: restored,
      scope: const Scope.mistakes(),
      now: now,
    );
    expect(session.map((q) => q.id).toSet(), {a.id, b.id});
  });

  testWidgets('steigt die Streak, zündet die Flamme und die Zahl rollt hoch', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        locale: const Locale('de'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: const Scaffold(
          body: StreakCelebration(
            streak: 7,
            highlight: 'Eine ganze Woche am Stück!',
            footer: 'Heute beantwortet: 10 von 10 Fragen',
          ),
        ),
      ),
    );
    StreakFlame flame() => tester.widget(find.byType(StreakFlame));
    double opacityOf(String text) => tester
        .widget<Opacity>(
          find.ancestor(of: find.text(text), matching: find.byType(Opacity)),
        )
        .opacity;

    expect(flame().active, isFalse);
    expect(opacityOf('6'), 1);
    expect(opacityOf('7'), 0);

    // Die Flamme flackert danach weiter, deshalb kein pumpAndSettle.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 3));
    expect(flame().active, isTrue);
    expect(flame().streak, 7);
    expect(opacityOf('6'), 0);
    expect(opacityOf('7'), 1);
    expect(find.text('Eine ganze Woche am Stück!'), findsOneWidget);
  });

  group('Startanimation', () {
    Widget app({bool reduceMotion = false}) => MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: StartupAnimation(child: child!),
      ),
      home: const Scaffold(body: Text('Inhalt')),
    );

    testWidgets('läuft einmal und gibt dann die App frei', (tester) async {
      await tester.pumpWidget(app());
      expect(find.text('FIAE Trainer'), findsOneWidget);
      // Die App darunter ist von Anfang an aufgebaut.
      expect(find.text('Inhalt'), findsOneWidget);

      // Kurz vor dem Ende ist sie noch da, danach verschwindet sie von selbst.
      await tester.pump();
      await tester.pump(StartupAnimation.duration * 0.7);
      expect(find.text('FIAE Trainer'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('FIAE Trainer'), findsNothing);
      expect(find.text('Inhalt'), findsOneWidget);
    });

    testWidgets('ein Tipp blendet sofort aus', (tester) async {
      await tester.pumpWidget(app());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byType(StartupAnimation));
      // Es bleibt nur das Ausblenden, ein Fünftel der Laufzeit.
      await tester.pump();
      await tester.pump(StartupAnimation.duration * 0.21);
      await tester.pump();
      expect(find.text('FIAE Trainer'), findsNothing);
    });

    testWidgets('entfällt, wenn Bewegung reduziert ist', (tester) async {
      await tester.pumpWidget(app(reduceMotion: true));
      expect(find.text('FIAE Trainer'), findsNothing);
      expect(find.text('Inhalt'), findsOneWidget);
    });
  });

  testWidgets('Fehlerliste ist vom Start aus erreichbar', (tester) async {
    container
        .read(appStoreProvider.notifier)
        .recordAnswer(
          content.question('ws-bbig-001')!,
          correct: false,
          seconds: 5,
        );
    await pumpApp(tester);
    await tester.scrollUntilVisible(
      find.text('Fehlerliste'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('1 Frage zuletzt falsch beantwortet'), findsOneWidget);
    await tester.tap(find.text('Fehlerliste'));
    await tester.pumpAndSettle();
    expect(find.text('1 offene Frage'), findsOneWidget);
    expect(find.text('1 Fehler wiederholen'), findsOneWidget);
  });

  testWidgets('Lernsitzung: Antwort prüfen zeigt Auflösung und Erklärung', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Heute'), findsOneWidget);
    expect(find.text('10 Fragen lernen'), findsOneWidget);

    await tester.tap(find.text('10 Fragen lernen'));
    await tester.pumpAndSettle();
    expect(find.text('1/10'), findsOneWidget);
    expect(find.text('WARUM IST DAS SO?'), findsNothing);

    await answerCurrent(tester);
    now = now.add(const Duration(seconds: 12));
    await tester.tap(find.text('Prüfen'));
    await tester.pumpAndSettle();

    expect(find.text('WARUM IST DAS SO?'), findsOneWidget);
    expect(find.text('Weiter'), findsOneWidget);
    final data = container.read(appStoreProvider);
    expect(data.cards, hasLength(1));
    expect(data.days[dayKey(now)]!.seconds, 12);
  });

  testWidgets('Lernsitzung: überspringen, zurück- und wieder vorblättern', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('10 Fragen lernen'));
    await tester.pumpAndSettle();
    expect(find.text('1/10'), findsOneWidget);

    // Überspringen bewertet nichts.
    await tester.tap(find.text('Überspringen'));
    await tester.pumpAndSettle();
    expect(find.text('2/10'), findsOneWidget);
    expect(container.read(appStoreProvider).cards, isEmpty);

    // Zurück zur übersprungenen Frage, sie lässt sich noch beantworten.
    await tester.tap(find.byTooltip('Vorherige Frage'));
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^1/')), findsOneWidget);
    await answerCurrent(tester);
    await tester.tap(find.text('Prüfen'));
    await tester.pumpAndSettle();
    expect(find.text('WARUM IST DAS SO?'), findsOneWidget);
    expect(find.text('Überspringen'), findsNothing);
    expect(container.read(appStoreProvider).cards, hasLength(1));

    // Vor und wieder zurück: die Auflösung steht noch da.
    await tester.tap(find.text('Weiter'));
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^2/')), findsOneWidget);
    expect(find.text('WARUM IST DAS SO?'), findsNothing);
    await tester.tap(find.byTooltip('Vorherige Frage'));
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^1/')), findsOneWidget);
    expect(find.text('WARUM IST DAS SO?'), findsOneWidget);
    expect(container.read(appStoreProvider).cards, hasLength(1));
  });

  testWidgets('Lernsitzung: Beenden fragt vorher nach', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('10 Fragen lernen'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Sitzung beenden'));
    await tester.pumpAndSettle();
    expect(find.text('Sitzung beenden?'), findsOneWidget);
    await tester.tap(find.text('Weiterlernen'));
    await tester.pumpAndSettle();
    expect(find.text('1/10'), findsOneWidget);

    await tester.tap(find.byTooltip('Sitzung beenden'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beenden'));
    await tester.pumpAndSettle();
    expect(find.text('Heute'), findsOneWidget);
    expect(find.text('1/10'), findsNothing);
  });

  testWidgets('Tabs lassen sich wischen und bleiben mit der Leiste synchron', (
    tester,
  ) async {
    await pumpApp(tester);
    int selected() =>
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;
    expect(selected(), 0);

    // Nach links wischen: Start -> Themen -> Statistik.
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(selected(), 1);
    expect(find.byIcon(Icons.search_rounded), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(selected(), 2);

    // Zurückwischen.
    await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(selected(), 1);

    // Ein Tipp über mehrere Tabs hinweg landet genau dort.
    await tester.tap(find.text('Einstellungen'));
    await tester.pumpAndSettle();
    expect(selected(), 3);
    expect(find.text('Neue Fragen pro Tag'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(selected(), 0);
    expect(find.text('Heute'), findsOneWidget);
  });

  testWidgets('Suche findet Themen und zeigt die Lupe', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Themen'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.search_rounded), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'sql');
    await tester.pumpAndSettle();
    expect(find.text('SQL'), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'xyzxyz');
    await tester.pumpAndSettle();
    expect(find.text('Nichts gefunden'), findsOneWidget);
  });

  testWidgets('Testprüfung zeigt erst nach der Abgabe die Note', (
    tester,
  ) async {
    await pumpApp(tester);
    GoRouter.of(tester.element(find.text('Heute'))).push('/exam');
    await tester.pumpAndSettle();

    await tester.tap(find.text('5 Fragen'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Prüfung starten'));
    await tester.tap(find.text('Prüfung starten'));
    await tester.pumpAndSettle();
    expect(find.text('Frage 1 von 5'), findsOneWidget);

    for (var i = 0; i < 5; i++) {
      await answerCurrent(tester);
      expect(find.text('WARUM IST DAS SO?'), findsNothing);
      await tester.tap(find.text(i == 4 ? 'Abgeben' : 'Weiter'));
      await tester.pumpAndSettle();
    }
    // Abgabe bestätigen.
    await tester.tap(find.widgetWithText(TextButton, 'Abgeben'));
    await tester.pumpAndSettle();

    expect(find.text('Note'), findsOneWidget);
    final exam = container.read(appStoreProvider).exams.single;
    expect(exam.total, 5);
    expect(container.read(appStoreProvider).cards, hasLength(5));
  });

  group('Neue Fragearten', () {
    final number = content.question('ap1-wi-003')!;
    final order = content.question('pl-vm-003')!;
    final match = content.question('ap1-net-004')!;

    test('Zahleneingabe versteht Komma, Punkt und Tausenderpunkte', () {
      expect(parseNumberInput('275'), 275000);
      expect(parseNumberInput(' 2,5 '), 2500);
      expect(parseNumberInput('2.5'), 2500);
      expect(parseNumberInput('1.250,5'), 1250500);
      expect(parseNumberInput('16.000'), 16000000);
      expect(parseNumberInput('abc'), isNull);
      expect(parseNumberInput(''), isNull);
      expect(formatThousandths(2500), '2,5');
      expect(formatThousandths(275000), '275');
      expect(formatThousandths(-1250), '-1,25');
    });

    test('Bewertung je Art', () {
      expect(number.isCorrect([275000]), isTrue);
      expect(number.isCorrect([274000]), isFalse);
      expect(number.isComplete(const []), isFalse);

      expect(order.isCorrect([0, 1, 2, 3, 4]), isTrue);
      expect(order.isCorrect([1, 0, 2, 3, 4]), isFalse);

      expect(match.isCorrect([0, 1, 2, 3, 4]), isTrue);
      expect(match.isCorrect([1, 0, 2, 3, 4]), isFalse);
      expect(match.isComplete([0, 1, -1, 3, 4]), isFalse);
      expect(
        match.describe([1, 0, 2, 3, 4], unassigned: '-').first,
        'HTTP → Port 443',
      );
    });

    test('eine Reihenfolge-Frage startet nie schon gelöst', () {
      for (var seed = 0; seed < 200; seed++) {
        expect(
          order.isCorrect(shuffledOrder(order, math.Random(seed))),
          isFalse,
        );
      }
    });

    Future<List<int>> pumpInput(
      WidgetTester tester,
      Question q,
      List<int> shown,
      Future<void> Function() act,
    ) async {
      var answer = q.initialAnswer(shown);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(Brightness.light),
          locale: const Locale('de'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) => AnswerInput(
                  question: q,
                  order: shown,
                  answer: answer,
                  resolved: false,
                  onChanged: (value) => setState(() => answer = value),
                ),
              ),
            ),
          ),
        ),
      );
      await act();
      return answer;
    }

    testWidgets('Zahl eingeben', (tester) async {
      final answer = await pumpInput(tester, number, const [], () async {
        await tester.enterText(find.byType(TextField), '275');
        await tester.pump();
      });
      expect(number.isCorrect(answer), isTrue);
    });

    testWidgets('Reihenfolge durch Ziehen ändern', (tester) async {
      final answer = await pumpInput(
        tester,
        order,
        const [1, 0, 2, 3, 4],
        () async {
          // Den ersten Eintrag am Griff unter den zweiten ziehen.
          final handles = find.byIcon(Icons.drag_indicator_rounded);
          final distance =
              tester.getCenter(handles.at(1)).dy -
              tester.getCenter(handles.at(0)).dy;
          await tester.timedDrag(
            handles.first,
            Offset(0, distance + 10),
            const Duration(milliseconds: 600),
          );
          await tester.pumpAndSettle();
        },
      );
      expect(answer, [0, 1, 2, 3, 4]);
    });

    testWidgets('Zuordnung über die Auswahl treffen', (tester) async {
      final answer = await pumpInput(
        tester,
        match,
        const [0, 1, 2, 3, 4],
        () async {
          for (final port in [
            'Port 80',
            'Port 443',
            'Port 22',
            'Port 25',
            'Port 53',
          ]) {
            await tester.ensureVisible(find.text('Auswählen').first);
            await tester.tap(find.text('Auswählen').first);
            await tester.pumpAndSettle();
            await tester.tap(find.text(port).last);
            await tester.pumpAndSettle();
          }
        },
      );
      expect(match.isCorrect(answer), isTrue);
    });
  });
}
