import 'dart:io';

import 'package:fiae_trainer/app.dart';
import 'package:fiae_trainer/data/content_loader.dart';
import 'package:fiae_trainer/data/storage.dart';
import 'package:fiae_trainer/l10n/l10n.dart';
import 'package:fiae_trainer/logic/backup.dart';
import 'package:fiae_trainer/logic/fsrs.dart';
import 'package:fiae_trainer/logic/markup.dart';
import 'package:fiae_trainer/logic/report.dart';
import 'package:fiae_trainer/logic/session.dart';
import 'package:fiae_trainer/logic/stats.dart';
import 'package:fiae_trainer/models/app_data.dart';
import 'package:fiae_trainer/models/content.dart';
import 'package:fiae_trainer/screens/home_screen.dart';
import 'package:fiae_trainer/services/home_widget_service.dart';
import 'package:fiae_trainer/state/app_store.dart';
import 'package:fiae_trainer/widgets/question_actions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class _RecordingWidgetService implements HomeWidgetService {
  Map<String, WidgetDay>? forecast;
  WidgetDay? fallback;

  @override
  bool get supported => true;
  @override
  Future<void> update(
    Map<String, WidgetDay> forecast,
    WidgetDay fallback,
  ) async {
    this.forecast = forecast;
    this.fallback = fallback;
  }

  @override
  Future<bool> canPin() async => false;
  @override
  Future<void> requestPin() async {}
}

void main() {
  final content = parseContent([
    for (final name in subjectFiles)
      File('assets/questions/$name.json').readAsStringSync(),
  ]);
  final now = DateTime(2026, 12, 10, 15);
  final l10n = lookupAppLocalizations(const Locale('de'));

  late MemoryStorage storage;
  late ProviderContainer container;
  late _RecordingWidgetService widgetService;
  final opened = <Uri>[];

  void start([AppData data = const AppData()]) {
    storage = MemoryStorage(data);
    widgetService = _RecordingWidgetService();
    opened.clear();
    container = ProviderContainer(
      overrides: [
        contentProvider.overrideWithValue(content),
        storageProvider.overrideWithValue(storage),
        initialDataProvider.overrideWithValue(data),
        clockProvider.overrideWithValue(() => now),
        homeWidgetServiceProvider.overrideWithValue(widgetService),
        linkOpenerProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
      ],
    );
  }

  setUp(start);
  tearDown(() => container.dispose());

  /// Lernstand einer Frage, die zuletzt vor [daysAgo] Tagen dran war.
  CardState card(double stability, {int daysAgo = 1}) => CardState(
    stability: stability,
    difficulty: 5,
    due: now.add(const Duration(days: 30)),
    lastReview: now.subtract(Duration(days: daysAgo)),
    reps: 2,
    lapses: 0,
  );

  Topic topic(String subject, String category, String id) => content
      .category('$subject/$category')!
      .topics
      .firstWhere((t) => t.id == id);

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

  group('Auszeichnung', () {
    test('Codeblöcke zwischen ``` werden erkannt, die Sprache überlesen', () {
      expect(
        parseBlocks('Was gibt das aus?\n```sql\nSELECT 1;\n```\nUnd dann?'),
        [
          const MarkupPart('Was gibt das aus?', code: false),
          const MarkupPart('SELECT 1;', code: true),
          const MarkupPart('Und dann?', code: false),
        ],
      );
    });

    test('Einrückung im Code bleibt erhalten', () {
      final parts = parseBlocks('```\nfür i von 1 bis 3\n    x := x + i\n```');
      expect(parts.single.text, 'für i von 1 bis 3\n    x := x + i');
    });

    test('ältere Schreibweise: nach der Leerzeile folgt Code', () {
      expect(
        parseBlocks('Frage?\n\nx := 1\ny := 2', codeAfterBlankLine: true),
        [
          const MarkupPart('Frage?', code: false),
          const MarkupPart('x := 1\ny := 2', code: true),
        ],
      );
      // Ohne den Schalter bleibt es Fließtext, etwa in Erklärungen.
      expect(parseBlocks('Erster Absatz.\n\nZweiter.').single.code, isFalse);
    });

    test('ein nicht geschlossener Block verschluckt nichts', () {
      final parts = parseBlocks('Text\n```\noffen');
      expect(parts.every((p) => !p.code), isTrue);
      expect(parts.map((p) => p.text).join(), contains('offen'));
    });

    test('Code im Fließtext steht zwischen Backticks', () {
      expect(parseInline('Mit `GROUP BY` wird gruppiert.'), [
        const MarkupPart('Mit ', code: false),
        const MarkupPart('GROUP BY', code: true),
        const MarkupPart(' wird gruppiert.', code: false),
      ]);
      expect(parseInline('Ein ` allein').single.text, 'Ein ` allein');
      expect(parseInline('`a` und `b').map((p) => p.text).join(), 'a und `b');
    });
  });

  group('Inhalte', () {
    test('Bilder der Fragen liegen im Projekt und sind beschrieben', () {
      final withImage = content.allQuestions.where((q) => q.image != null);
      expect(withImage, isNotEmpty);
      for (final q in withImage) {
        expect(File(q.image!).existsSync(), isTrue, reason: q.id);
        expect(q.imageAlt, isNotEmpty, reason: q.id);
      }
    });

    test('eine Frage mit Bild ohne Beschreibung wird abgelehnt', () {
      expect(
        () => Question.fromJson(
          {
            'id': 'x-1',
            'type': 'single',
            'question': 'Was zeigt das Bild?',
            'image': 'bild.svg',
            'options': ['a', 'b'],
            'correct': [0],
            'explanation': 'Darum.',
          },
          subjectId: 's',
          categoryId: 'c',
          topicId: 't',
        ),
        throwsFormatException,
      );
    });

    test('Spickzettel-Abschnitte haben Titel und Inhalt', () {
      var sections = 0;
      for (final subject in content.subjects) {
        for (final category in subject.categories) {
          for (final t in category.topics) {
            for (final section in t.sheet) {
              sections++;
              expect(section.title, isNotEmpty, reason: t.id);
              expect(
                (section.text ?? section.code)!.trim(),
                isNotEmpty,
                reason: '${t.id}: ${section.title}',
              );
            }
          }
        }
      }
      expect(sections, greaterThan(0));
    });
  });

  group('Frage melden', () {
    test('öffnet ein vorausgefülltes Issue mit der Fragen-ID', () {
      final q = content.question('al-ktrl-002')!;
      final uri = reportIssueUri(content, q);
      expect(uri.host, 'github.com');
      expect(uri.path, '/$issueRepository/issues/new');
      expect(uri.queryParameters['title'], startsWith('Frage al-ktrl-002: '));
      final body = uri.queryParameters['body']!;
      expect(body, contains('`al-ktrl-002`'));
      expect(
        body,
        contains('Algorithmen › Programmlogik › Kontrollstrukturen'),
      );
      // Der ganze Fragetext samt Code steht als Zitat darin.
      expect(body, contains('> summe := 0'));
    });
  });

  group('Lesezeichen und Notizen', () {
    test('werden gespeichert und überstehen Sicherung und Zurücksetzen', () {
      final store = container.read(appStoreProvider.notifier);
      store.setBookmark('ws-bbig-001', marked: true);
      store.setNote('ws-bbig-002', '  Vor der Prüfung ansehen  ');
      store.recordAnswer(
        content.question('ws-bbig-003')!,
        correct: true,
        seconds: 5,
        rating: Rating.good,
      );

      final data = container.read(appStoreProvider);
      expect(data.bookmarks, {'ws-bbig-001'});
      expect(data.notes, {'ws-bbig-002': 'Vor der Prüfung ansehen'});
      expect(storage.data.bookmarks, {'ws-bbig-001'});
      expect(savedQuestions(content, data).map((q) => q.id), [
        'ws-bbig-001',
        'ws-bbig-002',
      ]);

      final restored = decodeBackup(encodeBackup(data, now)).data;
      expect(restored.bookmarks, data.bookmarks);
      expect(restored.notes, data.notes);

      store.resetProgress();
      final after = container.read(appStoreProvider);
      expect(after.cards, isEmpty);
      expect(after.bookmarks, {'ws-bbig-001'});
      expect(after.notes, hasLength(1));

      store.setNote('ws-bbig-002', '   ');
      store.setBookmark('ws-bbig-001', marked: false);
      expect(container.read(appStoreProvider).notes, isEmpty);
      expect(container.read(appStoreProvider).bookmarks, isEmpty);
    });

    test('ältere Daten ohne Lesezeichen lassen sich lesen', () {
      final data = AppData.fromJson({'version': 1});
      expect(data.bookmarks, isEmpty);
      expect(data.notes, isEmpty);
    });

    test('die Merkliste lässt sich üben', () {
      final data = AppData(bookmarks: const {'ws-bbig-001', 'al-sql-001'});
      final session = buildSession(
        content: content,
        data: data,
        scope: const Scope.bookmarks(),
        now: now,
      );
      expect(session.map((q) => q.id).toSet(), data.bookmarks);
    });

    testWidgets('Lesezeichen und Notiz in der Lernsitzung', (tester) async {
      await pumpApp(tester);
      final q = content.question('ws-bbig-001')!;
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

      await tester.tap(find.byTooltip(l10n.bookmarkAdd));
      await tester.pumpAndSettle();
      expect(container.read(appStoreProvider).bookmarks, {q.id});
      expect(find.byTooltip(l10n.bookmarkRemove), findsOneWidget);

      await tester.tap(find.byTooltip(l10n.questionMenu));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.noteAdd));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Frist merken');
      await tester.tap(find.text(l10n.save));
      await tester.pumpAndSettle();
      expect(container.read(appStoreProvider).notes, {q.id: 'Frist merken'});

      await tester.tap(find.byTooltip(l10n.questionMenu));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.reportQuestion));
      await tester.pumpAndSettle();
      expect(opened.single.queryParameters['title'], contains(q.id));
    });

    testWidgets('die Merkliste zeigt gemerkte Fragen mit Notiz', (
      tester,
    ) async {
      start(
        const AppData(
          bookmarks: {'ws-bbig-001'},
          notes: {'ws-bbig-001': 'Frist merken'},
        ),
      );
      await pumpApp(tester);
      router(tester).push('/bookmarks');
      await tester.pumpAndSettle();

      expect(find.text(l10n.savedQuestions(n: 1)), findsOneWidget);
      await tester.tap(
        find.text(plainFirstLine(content.question('ws-bbig-001')!.text)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Frist merken'), findsOneWidget);
    });
  });

  group('Schwächen-Training', () {
    test('übt die schwächsten Themen, das Schwächste zuerst', () {
      final weakTopic = topic('algorithmen', 'datenbanken', 'sql');
      final strongTopic = topic('wiso', 'ausbildung', 'bbig');
      final data = AppData(
        cards: {
          // Lange nicht gesehen und kaum gefestigt: sitzt schlecht.
          for (final q in weakTopic.questions.take(4))
            q.id: card(1, daysAgo: 20),
          // Gut gefestigt: keine Schwäche.
          for (final q in strongTopic.questions.take(4)) q.id: card(400),
        },
      );
      final weak = weakestTopics(content, data.cards, now);
      expect(weak.map((w) => w.topic.id), ['sql']);

      final session = buildSession(
        content: content,
        data: data,
        scope: const Scope.weakest(),
        now: now,
      );
      expect(session, isNotEmpty);
      expect(session.length, lessThanOrEqualTo(weakSessionSize));
      expect(session.every((q) => q.topicId == 'sql'), isTrue);
      // Schon beantwortete, schwache Fragen sind alle dabei.
      expect(
        session.map((q) => q.id),
        containsAll(weakTopic.questions.take(4).map((q) => q.id)),
      );
    });

    test('ohne Lernstand gibt es nichts zu üben', () {
      expect(
        buildSession(
          content: content,
          data: const AppData(),
          scope: const Scope.weakest(),
          now: now,
        ),
        isEmpty,
      );
    });

    testWidgets('der Startbildschirm nennt die Themen und startet die Runde', (
      tester,
    ) async {
      final weakTopic = topic('algorithmen', 'datenbanken', 'sql');
      start(
        AppData(
          cards: {
            for (final q in weakTopic.questions.take(4))
              q.id: card(1, daysAgo: 20),
          },
        ),
      );
      await pumpApp(tester);
      final row = find.text(l10n.weakTrainingTitle);
      await tester.scrollUntilVisible(
        row,
        300,
        scrollable: find
            .descendant(
              of: find.byType(HomeScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      expect(find.text(weakTopic.title), findsOneWidget);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.text(l10n.check), findsOneWidget);
    });
  });

  group('Homescreen-Widget', () {
    test('die Vorschau kennt Streak und fällige Fragen der nächsten Tage', () {
      final goal = DayActivity(
        byCategory: {
          'wiso/ausbildung': CategoryActivity(answered: streakGoalAnswers),
        },
      );
      final data = AppData(
        days: {dayKey(now): goal},
        settings: const Settings(newPerDay: 10),
      );
      final forecast = buildWidgetForecast(
        content: content,
        data: data,
        now: now,
        l10n: l10n,
      );
      expect(forecast, hasLength(widgetForecastDays));
      final today = forecast[dayKey(now)]!;
      expect(today.streak, 1);
      expect(today.goalReached, isTrue);
      expect(today.streakLabel, 'Tag in Folge');
      expect(today.dueLabel, '10 Fragen fällig');
      // Morgen zählt die Serie noch, das Ziel ist aber wieder offen.
      final tomorrow = forecast['2026-12-11']!;
      expect(tomorrow.streak, 1);
      expect(tomorrow.goalReached, isFalse);
      // Übermorgen ist sie ohne Lernen gerissen.
      expect(forecast['2026-12-12']!.streak, 0);
    });

    test('jede Änderung des Lernstands erreicht das Widget', () {
      start(const AppData(settings: Settings(language: AppLanguage.de)));
      container
          .read(appStoreProvider.notifier)
          .recordAnswer(
            content.question('ws-bbig-001')!,
            correct: true,
            seconds: 5,
            rating: Rating.good,
          );
      expect(widgetService.forecast, hasLength(widgetForecastDays));
      expect(widgetService.fallback!.dueLabel, l10n.widgetOpenApp);
    });
  });
}
