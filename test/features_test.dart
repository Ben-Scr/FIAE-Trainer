import 'dart:io';

import 'package:fiae_trainer/app.dart';
import 'package:fiae_trainer/data/content_loader.dart';
import 'package:fiae_trainer/data/storage.dart';
import 'package:fiae_trainer/logic/backup.dart';
import 'package:fiae_trainer/logic/session.dart';
import 'package:fiae_trainer/models/app_data.dart';
import 'package:fiae_trainer/screens/home_screen.dart';
import 'package:fiae_trainer/screens/topics_screen.dart';
import 'package:fiae_trainer/screens/settings_screen.dart';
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

  late MemoryStorage storage;
  late ProviderContainer container;
  final now = DateTime(2026, 12, 10, 15);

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

  ExamRecord exam(String id, int right) => ExamRecord(
    id: id,
    title: 'Alle Fächer',
    finishedAt: now,
    durationSeconds: 120,
    limitSeconds: 600,
    answers: [
      for (var i = 0; i < 4; i++)
        ExamAnswer(
          questionId: content.allQuestions[i].id,
          selected: const [0],
          correct: i < right,
        ),
    ],
  );

  test('Jedes Thema hat einen Lernzettel', () {
    for (final subject in content.subjects) {
      for (final category in subject.categories) {
        for (final topic in category.topics) {
          expect(topic.notes, isNotEmpty, reason: topic.title);
        }
      }
    }
  });

  group('Datensicherung', () {
    test('Export und Import ergeben denselben Stand', () {
      final store = container.read(appStoreProvider.notifier);
      final q = content.question('ws-bbig-001')!;
      store.recordAnswer(q, correct: false, seconds: 30);
      store.saveExam(exam('p1', 3));
      final before = container.read(appStoreProvider);

      final backup = decodeBackup(encodeBackup(before, now));
      expect(backup.exportedAt, now);
      expect(backup.data.toJson(), before.toJson());
    });

    test('lehnt fremden, unvollständigen und leeren Text ab', () {
      final good = encodeBackup(const AppData(), now);
      for (final bad in [
        '',
        '   ',
        'hallo',
        '{"a":1}',
        '[1,2]',
        good.substring(0, good.length - 5),
        '{"app":"fiae_trainer","version":99,"data":{}}',
        '{"app":"fiae_trainer","version":1}',
        '{"app":"fiae_trainer","version":1,"data":{"cards":5}}',
      ]) {
        expect(() => decodeBackup(bad), throwsFormatException, reason: bad);
      }
    });

    testWidgets('eingefügte Sicherung ersetzt die Daten nach Rückfrage', (
      tester,
    ) async {
      final other = AppData(mistakes: const {'ws-bbig-001': 2});
      await pumpApp(tester);
      router(tester).push('/backup');
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'kaputt');
      await tester.ensureVisible(find.text('Sicherung einspielen'));
      await tester.tap(find.text('Sicherung einspielen'));
      await tester.pumpAndSettle();
      expect(find.textContaining('keine vollständige Sicherung'), findsOne);

      await tester.enterText(find.byType(TextField), encodeBackup(other, now));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Sicherung einspielen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sicherung einspielen'));
      await tester.pumpAndSettle();
      expect(find.text('Sicherung einspielen?'), findsOne);
      expect(container.read(appStoreProvider).mistakes, isEmpty);
      await tester.tap(find.text('Ersetzen'));
      await tester.pumpAndSettle();
      expect(container.read(appStoreProvider).mistakes, {'ws-bbig-001': 2});
      expect(storage.data.mistakes, {'ws-bbig-001': 2});
    });
  });

  test('Fehlerliste lässt sich von Hand füllen und leeren', () {
    final store = container.read(appStoreProvider.notifier);
    store.setMistake('ws-bbig-001', listed: true);
    expect(container.read(appStoreProvider).mistakes, {
      'ws-bbig-001': mistakeClearCount,
    });
    store.setMistake('ws-bbig-001', listed: false);
    expect(container.read(appStoreProvider).mistakes, isEmpty);
  });

  test('Eine einzelne Frage lässt sich gezielt starten', () {
    final q = content.question('ws-bbig-001')!;
    final scope = Scope(
      subjectId: q.subjectId,
      categoryId: q.categoryId,
      topicId: q.topicId,
      questionId: q.id,
    );
    expect(content.allQuestions.where(scope.contains).map((q) => q.id), [q.id]);
  });

  testWidgets('Themenseite zeigt Spickzettel und Fragen, Quiz startet unten', (
    tester,
  ) async {
    await pumpApp(tester);
    router(tester).push('/subject/ap1');
    await tester.pumpAndSettle();
    await tester.tap(find.text('OSI-Modell'));
    await tester.pumpAndSettle();

    // Kein Quiz, sondern die Übersicht des Themas.
    expect(find.text('Prüfen'), findsNothing);
    expect(find.text('Spickzettel'), findsOne);
    final first = content.subject('ap1').categories.first.topics.first;
    expect(find.text(first.notes.first), findsNothing);
    await tester.tap(find.text('Spickzettel'));
    await tester.pumpAndSettle();
    expect(find.text(first.notes.first), findsOne);
    await tester.tap(find.text('Spickzettel'));
    await tester.pumpAndSettle();
    expect(find.text('Quiz starten'), findsOne);
    expect(first.id, 'osi');
    final list = find
        .descendant(
          of: find.byType(TopicScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    for (final q in first.questions) {
      final row = find.text(q.text.split('\n').first);
      await tester.scrollUntilVisible(row, 200, scrollable: list);
      expect(row, findsOne);
    }
    await tester.scrollUntilVisible(
      find.text(first.questions.first.text.split('\n').first),
      -200,
      scrollable: list,
    );

    // Das Lesezeichen setzt die Frage auf die Merkliste.
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byTooltip('Auf die Merkliste setzen').first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Auf die Merkliste setzen').first);
    await tester.pump();
    expect(container.read(appStoreProvider).bookmarks, {
      first.questions.first.id,
    });

    // Das Menü der Frage nimmt sie in die Fehlerliste auf.
    await tester.tap(find.byTooltip('Mehr zur Frage').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zur Fehlerliste hinzufügen'));
    await tester.pumpAndSettle();
    expect(container.read(appStoreProvider).mistakes.keys, [
      first.questions.first.id,
    ]);

    // Tipp auf eine Frage startet genau diese.
    await tester.tap(find.text(first.questions[1].text.split('\n').first));
    await tester.pumpAndSettle();
    expect(find.text('1/1'), findsOne);
    expect(find.text('Prüfen'), findsOne);
  });

  testWidgets('Fehlerliste: Frage von Hand entfernen und zurückholen', (
    tester,
  ) async {
    start(const AppData(mistakes: {'ws-bbig-001': 2}));
    await pumpApp(tester);
    router(tester).push('/mistakes');
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(content.question('ws-bbig-001')!.text.split('\n').first),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aus der Fehlerliste entfernen'));
    await tester.pumpAndSettle();
    expect(container.read(appStoreProvider).mistakes, isEmpty);
    expect(find.text('Keine offenen Fehler'), findsOne);
    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();
    expect(container.read(appStoreProvider).mistakes, {'ws-bbig-001': 2});
  });

  testWidgets('Prüfungsverlauf zeigt Kennzahlen und löscht nach Rückfrage', (
    tester,
  ) async {
    start(AppData(exams: [exam('neu', 4), exam('alt', 1)]));
    await pumpApp(tester);
    await tester.scrollUntilVisible(
      find.textContaining('2 Testprüfungen, zuletzt 100 %'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    router(tester).push('/exam/history');
    await tester.pumpAndSettle();
    expect(find.text('63 %'), findsOne); // Durchschnitt aus 100 und 25
    expect(find.text('100 %'), findsOne); // Bestwert
    expect(find.text('Verlauf'), findsOne);

    await tester.drag(find.textContaining('· 25 %'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Ergebnis löschen?'), findsOne);
    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();
    expect(container.read(appStoreProvider).exams.map((e) => e.id), ['neu']);
  });

  group('Ersteinrichtung', () {
    testWidgets('erscheint nur beim ersten Start und lässt sich überspringen', (
      tester,
    ) async {
      start(const AppData(settings: Settings(onboarded: false)));
      await pumpApp(tester);
      expect(find.text('Willkommen'), findsOne);
      expect(find.text('Heute'), findsNothing);
      await tester.tap(find.text('Überspringen'));
      await tester.pumpAndSettle();
      expect(find.text('Heute'), findsOne);
      expect(container.read(appStoreProvider).settings.onboarded, isTrue);
      expect(storage.data.settings.onboarded, isTrue);
    });

    testWidgets('übernimmt den gewählten Prüfungstermin', (tester) async {
      start(const AppData(settings: Settings(onboarded: false)));
      await pumpApp(tester);
      await tester.tap(find.text('Termin festlegen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('10.12.2026'), findsOne);
      await tester.tap(find.text('Loslegen'));
      await tester.pumpAndSettle();
      expect(
        container.read(appStoreProvider).settings.examDate,
        DateTime(2026, 12, 10),
      );
    });

    test('gespeicherte Daten ohne Kennzeichen gelten als eingerichtet', () {
      expect(Settings.fromJson(const {}).onboarded, isTrue);
    });
  });

  group('Sprache', () {
    testWidgets('lässt sich in den Einstellungen auf Englisch umstellen', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.text('Einstellungen'));
      await tester.pumpAndSettle();
      final arrow = find.byIcon(Icons.keyboard_arrow_down_rounded);
      // Bis zum Eintrag darunter scrollen, damit das Feld nicht unter der
      // Tab-Leiste liegt.
      await tester.scrollUntilVisible(
        find.text('Datensicherung'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(SettingsScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(arrow);
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('LANGUAGE'), findsOne);
      expect(find.text('English'), findsOne);
      expect(find.text('Settings'), findsWidgets);
      expect(find.text('Einstellungen'), findsNothing);
      expect(storage.data.settings.language, AppLanguage.en);
    });

    test('übersteht Speichern, ohne Angabe gilt die Systemsprache', () {
      const settings = Settings(language: AppLanguage.en);
      expect(Settings.fromJson(settings.toJson()).language, AppLanguage.en);
      expect(Settings.fromJson(const {}).language, AppLanguage.system);
    });
  });
}
