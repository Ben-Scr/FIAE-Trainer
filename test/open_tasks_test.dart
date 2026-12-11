import 'dart:io';
import 'dart:math';

import 'package:fiae_trainer/app.dart';
import 'package:fiae_trainer/data/content_loader.dart';
import 'package:fiae_trainer/data/storage.dart';
import 'package:fiae_trainer/logic/fsrs.dart';
import 'package:fiae_trainer/logic/session.dart';
import 'package:fiae_trainer/logic/stats.dart';
import 'package:fiae_trainer/models/app_data.dart';
import 'package:fiae_trainer/models/content.dart';
import 'package:fiae_trainer/state/app_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final content = parseContent([
    for (final name in subjectFiles)
      File('assets/questions/$name.json').readAsStringSync(),
  ]);
  final openTasks = content.allQuestions.where((q) => q.isOpen).toList();
  final now = DateTime(2026, 12, 10, 15);
  const fsrs = Fsrs();

  late MemoryStorage storage;
  late ProviderContainer container;

  void start([AppData data = const AppData()]) {
    storage = MemoryStorage(data);
    container = ProviderContainer(
      overrides: [
        contentProvider.overrideWithValue(content),
        storageProvider.overrideWithValue(storage),
        initialDataProvider.overrideWithValue(data),
        clockProvider.overrideWithValue(() => now),
      ],
    );
  }

  setUp(start);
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

  GoRouter router(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first));

  group('Offene Aufgaben', () {
    test('jede hat Musterlösung, Kernpunkte und eine gerade Punktzahl', () {
      expect(openTasks, isNotEmpty);
      for (final q in openTasks) {
        expect(q.modelAnswer, isNotEmpty, reason: q.id);
        expect(q.keyPoints.length, greaterThanOrEqualTo(2), reason: q.id);
        expect(q.points.isEven, isTrue, reason: q.id);
        // Jeder Codeblock ist wieder geschlossen.
        expect('```'.allMatches(q.modelAnswer).length.isEven, isTrue);
      }
      for (final id in ['ap1', 'planung', 'algorithmen']) {
        expect(
          content.subject(id).questions.where((q) => q.isOpen),
          isNotEmpty,
        );
      }
    });

    test('ohne Musterlösung oder mit ungerader Punktzahl abgelehnt', () {
      Question parse(Map<String, dynamic> json) => Question.fromJson(
        {'id': 'x', 'type': 'open', 'question': 'Erkläre …', ...json},
        subjectId: 's',
        categoryId: 'c',
        topicId: 't',
      );
      expect(() => parse({}), throwsFormatException);
      expect(
        () => parse({'solution': 'So.', 'points': 5}),
        throwsFormatException,
      );
      expect(parse({'solution': 'So.'}).points, 6);
    });

    test('die Selbsteinschätzung bestimmt Wertung und Punkte', () {
      final q = openTasks.firstWhere((q) => q.points == 6);
      expect(q.isComplete(const []), isFalse);
      expect(q.isCorrect([SelfRating.none.index]), isFalse);
      expect(q.isCorrect([SelfRating.partly.index]), isFalse);
      expect(q.isCorrect([SelfRating.solved.index]), isTrue);
      expect(q.isCorrect([SelfRating.easy.index]), isTrue);
      expect(q.pointsFor(const []), 0);
      expect(q.pointsFor([SelfRating.partly.index]), 3);
      expect(q.pointsFor([SelfRating.solved.index]), 6);
    });

    test('„teilweise“ kommt auf die Fehlerliste und früher wieder', () {
      final q = openTasks.first;
      final store = container.read(appStoreProvider.notifier);
      store.recordAnswer(
        q,
        correct: SelfRating.partly.passed,
        seconds: 90,
        rating: ratingOf(SelfRating.partly),
      );
      final data = container.read(appStoreProvider);
      expect(data.mistakes, contains(q.id));
      expect(
        data.cards[q.id]!.due.isBefore(fsrs.review(null, Rating.good, now).due),
        isTrue,
      );
    });

    test('offene Aufgaben zählen bis zu fünf Minuten Lernzeit', () {
      var clock = now;
      final timer = QuestionTimer(clock: () => clock)..start();
      clock = clock.add(const Duration(minutes: 4));
      expect(timer.takeSeconds(max: maxSecondsFor(openTasks.first)), 240);
      clock = clock.add(const Duration(minutes: 4));
      expect(timer.takeSeconds(max: maxSecondsFor(openTasks.first)), 60);
    });

    testWidgets('Lernsitzung: Lösung aufdecken und sich selbst einschätzen', (
      tester,
    ) async {
      final q = content.question('al-such-o01')!;
      await pumpApp(tester);
      router(tester).push(
        '/study',
        extra: Scope(
          subjectId: q.subjectId,
          categoryId: q.categoryId,
          topicId: q.topicId,
          questionId: q.id,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Prüfen'), findsNothing);
      expect(find.text('MUSTERLÖSUNG'), findsNothing);
      await tester.tap(find.text('Lösung zeigen'));
      await tester.pumpAndSettle();
      expect(find.text('MUSTERLÖSUNG'), findsOneWidget);
      expect(find.text('Wie gut war deine Antwort?'), findsOneWidget);
      expect(container.read(appStoreProvider).cards, isEmpty);

      await tester.tap(find.text('Gewusst'));
      await tester.pumpAndSettle();
      expect(find.text('1/1'), findsOneWidget);
      final data = container.read(appStoreProvider);
      expect(data.cards, contains(q.id));
      expect(data.mistakes, isEmpty);
    });
  });

  group('Prüfungssimulation', () {
    test('ein Kurztest enthält keine offenen Aufgaben', () {
      for (var seed = 0; seed < 20; seed++) {
        final exam = buildExam(
          content: content,
          subjectId: 'algorithmen',
          count: 20,
          random: Random(seed),
        );
        expect(exam.any((q) => q.isOpen), isFalse);
      }
    });

    test('ergibt in jedem Fach genau 100 Punkte, offene Aufgaben zuerst', () {
      for (final subject in content.subjects) {
        for (var seed = 0; seed < 20; seed++) {
          final exam = buildSimulation(
            content: content,
            subjectId: subject.id,
            random: Random(seed),
          );
          final reason = '${subject.id}, Seed $seed';
          expect(
            exam.fold(0, (sum, q) => sum + q.points),
            simulationPoints,
            reason: reason,
          );
          expect(exam.map((q) => q.id).toSet(), hasLength(exam.length));
          expect(exam.every((q) => q.subjectId == subject.id), isTrue);
          final open = exam.takeWhile((q) => q.isOpen).toList();
          expect(exam.skip(open.length).any((q) => q.isOpen), isFalse);
          expect(
            open.fold(0, (sum, q) => sum + q.points),
            lessThanOrEqualTo(simulationOpenPoints),
            reason: reason,
          );
          if (subject.questions.any((q) => q.isOpen)) {
            expect(open.length, greaterThanOrEqualTo(4), reason: reason);
          }
        }
      }
    });

    test('Punkte bestimmen das Ergebnis und überstehen das Speichern', () {
      final q = openTasks.firstWhere((q) => q.points == 6);
      final closed = content.question('ws-bbig-001')!;
      final record = ExamRecord(
        id: '1',
        title: 'Simulation',
        finishedAt: now,
        durationSeconds: 600,
        limitSeconds: 5400,
        answers: [
          ExamAnswer(
            questionId: q.id,
            selected: [SelfRating.partly.index],
            correct: false,
            text: 'Mein Versuch',
            points: 3,
            maxPoints: 6,
          ),
          ExamAnswer(
            questionId: closed.id,
            selected: const [1],
            correct: true,
            points: 2,
            maxPoints: 2,
          ),
        ],
      );
      expect(record.scored, isTrue);
      expect(record.percent, 63);

      container.read(appStoreProvider.notifier).saveExam(record);
      final data = container.read(appStoreProvider);
      expect(data.mistakes.keys, [q.id]);
      final restored = AppData.fromJson(data.toJson()).exams.single;
      expect(restored.points, 5);
      expect(restored.maxPoints, 8);
      expect(restored.answers.first.text, 'Mein Versuch');
      // Ein Kurztest wird weiter nach richtigen Antworten gewertet.
      expect(restored.answers.last.toJson().containsKey('text'), isFalse);
    });

    testWidgets('nach der Abgabe folgt die Selbstbewertung, dann die Note', (
      tester,
    ) async {
      await pumpApp(tester);
      router(tester).push('/exam');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Prüfungssimulation'));
      await tester.pumpAndSettle();
      expect(find.text('Alle Fächer'), findsNothing);
      await tester.tap(find.text('Planung'));
      await tester.pumpAndSettle();
      expect(find.text('90 Minuten wie in der echten Prüfung'), findsOneWidget);
      await tester.ensureVisible(find.text('Prüfung starten'));
      await tester.tap(find.text('Prüfung starten'));
      await tester.pumpAndSettle();

      // Die erste Aufgabe ist offen: Antwort notieren.
      expect(find.textContaining('Frage 1 von'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Meine Antwort');
      await tester.pumpAndSettle();
      while (find.text('Abgeben').evaluate().isEmpty) {
        await tester.tap(find.text('Weiter'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Abgeben'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Abgeben'));
      await tester.pumpAndSettle();

      expect(find.text('Offene Aufgaben bewerten'), findsOneWidget);
      expect(find.text('Meine Antwort'), findsOneWidget);
      expect(container.read(appStoreProvider).exams, isEmpty);
      final list = find.byType(Scrollable).first;
      while (find.text('Auswertung anzeigen').evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          find.text('Gewusst').first,
          200,
          scrollable: list,
        );
        // Nach der Wahl rückt der nächste unbewertete Knopf nach.
        final unrated = find.text('Gewusst').evaluate().length;
        for (var i = 0; i < unrated; i++) {
          await tester.ensureVisible(find.text('Gewusst').at(i));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Gewusst').at(i));
          await tester.pumpAndSettle();
        }
        await tester.drag(list, const Offset(0, -500));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Auswertung anzeigen'));
      await tester.pumpAndSettle();

      expect(find.text('Note'), findsOneWidget);
      final exam = container.read(appStoreProvider).exams.single;
      expect(exam.title, 'Simulation Planung');
      expect(exam.limitSeconds, 90 * 60);
      expect(exam.maxPoints, simulationPoints);
      final open = exam.answers.where(
        (a) => content.question(a.questionId)!.isOpen,
      );
      expect(open.every((a) => a.correct), isTrue);
      expect(open.first.text, 'Meine Antwort');
      expect(exam.points, open.fold(0, (sum, a) => sum + a.maxPoints!));
    });
  });

  group('Prüfungsreife', () {
    final wiso = content.subject('wiso');

    test('ohne Lernstand gibt es keine Prognose', () {
      final r = Readiness.overall(content, const {}, now);
      expect(r.hasData, isFalse);
      expect(r.percent, 0);
      expect(weakestTopics(content, const {}, now), isEmpty);
    });

    test('nicht gelernte Fragen zählen als nicht gewusst', () {
      final half = wiso.questions.take(wiso.questions.length ~/ 2);
      final cards = {
        for (final q in half) q.id: fsrs.review(null, Rating.easy, now),
      };
      final r = Readiness.of(wiso.questions, cards, now);
      expect(r.hasData, isTrue);
      expect(r.coveragePercent, inInclusiveRange(49, 50));
      expect(r.retention, greaterThan(0.9));
      expect(r.percent, inInclusiveRange(45, 50));
      // Die anderen Fächer sind unberührt und drücken die Gesamtprognose.
      expect(
        Readiness.overall(content, cards, now).percent,
        lessThan(r.percent),
      );
    });

    test('gerade erst falsch beantwortete Fragen gelten nicht als sicher', () {
      final card = fsrs.review(null, Rating.again, now);
      expect(expectedRecall(card, now), lessThan(0.6));
      expect(
        expectedRecall(fsrs.review(null, Rating.good, now), now),
        greaterThan(0.8),
      );
    });

    test(
      'die schwächsten Themen sind begonnene Themen, die schlecht sitzen',
      () {
        final weak = wiso.categories.first.topics.first;
        final strong = wiso.categories.first.topics.last;
        final cards = {
          for (final q in weak.questions)
            q.id: fsrs.review(null, Rating.again, now),
          for (final q in strong.questions)
            q.id: fsrs.review(null, Rating.easy, now),
        };
        final result = weakestTopics(content, cards, now);
        expect(result.map((t) => t.topic.id), [weak.id]);
        expect(result.single.subject.id, 'wiso');
      },
    );

    testWidgets('Startseite nennt die Prognose und führt zur Übersicht', (
      tester,
    ) async {
      start(
        AppData(
          cards: {
            for (final q in content.allQuestions)
              q.id: fsrs.review(null, Rating.easy, now),
          },
        ),
      );
      await pumpApp(tester);
      await tester.scrollUntilVisible(
        find.textContaining('Prüfungsreife ≈'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('100 % des Stoffs gelernt'), findsOneWidget);
      await tester.tap(find.textContaining('Prüfungsreife ≈'));
      await tester.pumpAndSettle();

      expect(find.text('Nach Fach'), findsOneWidget);
      expect(find.text('Stoff gelernt'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('keine Schwachstelle'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.textContaining('keine Schwachstelle'), findsOneWidget);
    });

    testWidgets('ohne Lernstand steht dort ein Hinweis statt einer Zahl', (
      tester,
    ) async {
      await pumpApp(tester);
      expect(
        find.text('Beantworte mindestens 10 Fragen für eine Prognose.'),
        findsOneWidget,
      );
    });
  });
}
