import 'dart:io';
import 'dart:math';

import 'package:fiae_trainer/data/content_loader.dart';

import 'dart:ui';

import 'package:fiae_trainer/l10n/app_localizations.dart';
import 'package:fiae_trainer/logic/fsrs.dart';
import 'package:fiae_trainer/logic/session.dart';
import 'package:fiae_trainer/logic/stats.dart';
import 'package:fiae_trainer/models/app_data.dart';
import 'package:fiae_trainer/models/content.dart';
import 'package:fiae_trainer/services/reminder_service.dart';
import 'package:flutter_test/flutter_test.dart';

Content loadTestContent() => parseContent([
  for (final name in subjectFiles)
    File('assets/questions/$name.json').readAsStringSync(),
]);

DayActivity answers(int n) => DayActivity(
  byCategory: {'ap1/netzwerk': CategoryActivity(seconds: 420, answered: n)},
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('de'));
  final now = DateTime(2026, 12, 10, 15);

  group('Fragen', () {
    final content = loadTestContent();

    test(
      'alle Dateien lassen sich laden und jede Frage hat eine Erklärung',
      () {
        expect(content.subjects.map((s) => s.id), subjectFiles);
        expect(content.allQuestions.length, greaterThanOrEqualTo(50));
        for (final q in content.allQuestions) {
          // Bei offenen Aufgaben erklärt die Musterlösung, was richtig ist.
          final text = q.isOpen ? q.modelAnswer : q.explanation;
          expect(text.length, greaterThan(40), reason: q.id);
        }
      },
    );

    test('eine Frage ohne Erklärung wird abgelehnt', () {
      expect(
        () => Question.fromJson(
          {
            'id': 'x',
            'type': 'single',
            'question': '?',
            'options': ['a', 'b'],
            'correct': [0],
            'explanation': ' ',
          },
          subjectId: 's',
          categoryId: 'c',
          topicId: 't',
        ),
        throwsFormatException,
      );
    });

    test('Mehrfachauswahl ist nur vollständig richtig', () {
      final q = content.question('ap1-sec-001')!;
      expect(q.isCorrect({0, 1, 2}), isTrue);
      expect(q.isCorrect({0, 1}), isFalse);
      expect(q.isCorrect({0, 1, 2, 3}), isFalse);
    });
  });

  group('FSRS', () {
    const fsrs = Fsrs();

    test(
      'erste richtige Antwort wird nach wenigen Tagen fällig, falsche morgen',
      () {
        final good = fsrs.review(null, Rating.good, now);
        final again = fsrs.review(null, Rating.again, now);
        expect(daysBetween(now, good.due), 4);
        expect(daysBetween(now, again.due), 1);
        expect(again.lapses, 1);
      },
    );

    test('der Abstand wächst mit jeder richtigen Wiederholung', () {
      var card = fsrs.review(null, Rating.good, now);
      var when = now;
      var lastInterval = 0;
      for (var i = 0; i < 4; i++) {
        when = card.due;
        final next = fsrs.review(card, Rating.good, when);
        final interval = daysBetween(when, next.due);
        expect(interval, greaterThan(lastInterval));
        lastInterval = interval;
        card = next;
      }
      expect(masteryOf(card), Mastery.secure);
    });

    test('„unsicher“ führt zu einem kürzeren Abstand als „gut“', () {
      final first = fsrs.review(null, Rating.good, now);
      final hard = fsrs.review(first, Rating.hard, first.due);
      final good = fsrs.review(first, Rating.good, first.due);
      expect(hard.stability, lessThan(good.stability));
    });

    test('eine falsche Antwort wirft die Frage zurück', () {
      var card = fsrs.review(null, Rating.good, now);
      card = fsrs.review(card, Rating.good, card.due);
      final lapsed = fsrs.review(card, Rating.again, card.due);
      expect(lapsed.stability, lessThan(card.stability));
      expect(lapsed.difficulty, greaterThan(card.difficulty));
    });

    test(
      'die Abrufwahrscheinlichkeit liegt am Fälligkeitstag bei etwa 90 %',
      () {
        final card = fsrs.review(null, Rating.good, now);
        expect(fsrs.retrievability(card, now), 1);
        expect(fsrs.retrievability(card, card.due), closeTo(0.9, 0.02));
      },
    );

    test('vor dem Prüfungstermin wird jede Frage noch einmal fällig', () {
      final exam = DateTime(2026, 12, 13);
      final card = fsrs.review(null, Rating.easy, now, examDate: exam);
      expect(card.due, DateTime(2026, 12, 12));
    });
  });

  group('Streak', () {
    test('ein Tag zählt erst ab zehn beantworteten Fragen', () {
      expect(currentStreak({'2026-12-10': answers(9)}, now), 0);
      expect(currentStreak({'2026-12-10': answers(10)}, now), 1);
    });

    test('die Serie bleibt bestehen, solange heute noch offen ist', () {
      final days = {
        '2026-12-08': answers(12),
        '2026-12-09': answers(10),
        '2026-12-10': answers(4),
      };
      expect(currentStreak(days, now), 2);
    });

    test('ein verpasster Tag setzt die Serie zurück, der Rekord bleibt', () {
      final days = {
        '2026-12-01': answers(10),
        '2026-12-02': answers(10),
        '2026-12-03': answers(10),
        '2026-12-08': answers(18),
      };
      expect(currentStreak(days, now), 0);
      expect(longestStreak(days), 3);
    });

    test('die Serie läuft über den Monatswechsel', () {
      final days = {'2026-11-30': answers(10), '2026-12-01': answers(10)};
      expect(longestStreak(days), 2);
    });
  });

  group('Streak-Stufen und Anlässe', () {
    Map<String, DayActivity> run(int length, {DateTime? end}) {
      final last = end ?? now;
      return {
        for (var i = 0; i < length; i++)
          dayKey(DateTime(last.year, last.month, last.day - i)): answers(10),
      };
    }

    test('die Flamme wird ab 3, 7, 30 und 100 Tagen stärker', () {
      expect([0, 2, 3, 6, 7, 29, 30, 99, 100, 400].map(streakTier), [
        0,
        0,
        1,
        1,
        2,
        2,
        3,
        3,
        4,
        4,
      ]);
    });

    test('Meilensteine werden genannt, gewöhnliche Tage nicht', () {
      expect(streakHighlight(run(7), now, l10n), contains('Woche'));
      expect(streakHighlight(run(30), now, l10n), contains('Monat'));
      expect(streakHighlight(run(5), now, l10n), isNull);
    });

    test('solange heute offen ist, gibt es keinen Anlass', () {
      final days = run(7, end: DateTime(2026, 12, 9));
      expect(currentStreak(days, now), 7);
      expect(streakHighlight(days, now, l10n), isNull);
    });

    test('ein neuer Rekord wird nur an dem Tag gemeldet, an dem er fällt', () {
      final old = run(4, end: DateTime(2026, 11, 20));
      expect(streakHighlight({...old, ...run(4)}, now, l10n), isNull);
      expect(
        streakHighlight({...old, ...run(5)}, now, l10n),
        contains('Rekord'),
      );
      expect(streakHighlight({...old, ...run(6)}, now, l10n), isNull);
    });
  });

  group('Lernzeit', () {
    test('pro Frage zählen höchstens 60 Sekunden', () {
      var time = DateTime(2026, 12, 10, 12);
      final timer = QuestionTimer(clock: () => time)..start();
      time = time.add(const Duration(seconds: 20));
      expect(timer.takeSeconds(), 20);
      time = time.add(const Duration(minutes: 10));
      expect(timer.takeSeconds(), 40);
      expect(timer.takeSeconds(), 0);
    });

    test('im Hintergrund läuft keine Zeit', () {
      var time = DateTime(2026, 12, 10, 12);
      final timer = QuestionTimer(clock: () => time)..start();
      time = time.add(const Duration(seconds: 10));
      timer.pause();
      time = time.add(const Duration(seconds: 30));
      timer.resume();
      time = time.add(const Duration(seconds: 5));
      expect(timer.takeSeconds(), 15);
    });
  });

  group('Sitzung', () {
    final content = loadTestContent();

    test('gleiche Themen folgen nicht direkt aufeinander', () {
      final mixed = interleave(['a1', 'a2', 'a3', 'b1', 'c1'], (s) => s[0]);
      for (var i = 1; i < mixed.length; i++) {
        expect(mixed[i][0], isNot(mixed[i - 1][0]));
      }
    });

    test('„Heute fällig“ beachtet das Tageslimit für neue Fragen', () {
      const data = AppData(settings: Settings(newPerDay: 5));
      final session = buildSession(
        content: content,
        data: data,
        scope: const Scope.all(),
        now: now,
      );
      expect(session, hasLength(5));
      expect(dueCount(content, data, now), 5);
    });

    test(
      'fällige Fragen kommen vor neuen, die am stärksten vergessene zuerst',
      () {
        const fsrs = Fsrs();
        final questions = content.subject('wiso').questions;
        final old = fsrs.review(null, Rating.good, DateTime(2026, 11, 1));
        final recent = fsrs.review(null, Rating.good, DateTime(2026, 12, 5));
        final data = AppData(
          cards: {questions[0].id: recent, questions[5].id: old},
        );
        final session = buildSession(
          content: content,
          data: data,
          scope: const Scope(subjectId: 'wiso'),
          now: now,
        );
        expect(session, hasLength(defaultSessionSize));
        expect(session.first.id, questions[5].id);
        expect(session.every((q) => q.subjectId == 'wiso'), isTrue);
      },
    );

    test('eine Testprüfung deckt alle Kategorien des Fachs ab', () {
      final exam = buildExam(
        content: content,
        subjectId: 'ap1',
        count: 8,
        random: Random(1),
      );
      expect(exam, hasLength(8));
      expect(exam.map((q) => q.id).toSet(), hasLength(8));
      expect(
        exam.map((q) => q.categoryId).toSet(),
        hasLength(content.subject('ap1').categories.length),
      );
    });
  });

  group('Notenschlüssel', () {
    test('Grenzen nach IHK', () {
      expect(Grade.fromPercent(100).value, 1);
      expect(Grade.fromPercent(92).value, 1);
      expect(Grade.fromPercent(91).value, 2);
      expect(Grade.fromPercent(81).value, 2);
      expect(Grade.fromPercent(80).value, 3);
      expect(Grade.fromPercent(67).value, 3);
      expect(Grade.fromPercent(66).value, 4);
      expect(Grade.fromPercent(50).value, 4);
      expect(Grade.fromPercent(49).value, 5);
      expect(Grade.fromPercent(30).value, 5);
      expect(Grade.fromPercent(29).value, 6);
      expect(Grade.fromPercent(50).passed, isTrue);
      expect(Grade.fromPercent(49).passed, isFalse);
    });
  });

  group('Erinnerungen', () {
    const on = Settings(reminderEnabled: true, reminderHour: 18);

    test('ausgeschaltet wird nichts geplant', () {
      expect(
        planReminders(
          settings: const Settings(),
          goalReachedToday: false,
          streak: 0,
          now: now,
          l10n: l10n,
        ),
        isEmpty,
      );
    });

    test('heute entfällt, wenn das Tagesziel erreicht ist', () {
      final open = planReminders(
        settings: on,
        goalReachedToday: false,
        streak: 0,
        now: now,
        l10n: l10n,
      );
      final done = planReminders(
        settings: on,
        goalReachedToday: true,
        streak: 0,
        now: now,
        l10n: l10n,
      );
      expect(open.first.when, DateTime(2026, 12, 10, 18));
      expect(done.first.when, DateTime(2026, 12, 11, 18));
    });

    test('ist die Uhrzeit vorbei, beginnt die Planung morgen', () {
      final late = DateTime(2026, 12, 10, 19);
      final plan = planReminders(
        settings: on,
        goalReachedToday: false,
        streak: 0,
        now: late,
        l10n: l10n,
      );
      expect(plan.first.when, DateTime(2026, 12, 11, 18));
    });

    test('eine laufende Streak wird im Text genannt', () {
      final plan = planReminders(
        settings: on,
        goalReachedToday: false,
        streak: 12,
        now: now,
        l10n: l10n,
      );
      expect(plan.first.title, contains('12-Tage-Streak'));
      expect(plan[1].title, isNot(contains('Streak')));
    });
  });

  test('Nutzerdaten überstehen Speichern und Laden', () {
    const fsrs = Fsrs();
    final data = AppData(
      cards: {'ap1-osi-001': fsrs.review(null, Rating.good, now)},
      days: {'2026-12-10': answers(14)},
      exams: [
        ExamRecord(
          id: '1',
          title: 'WiSo',
          finishedAt: now,
          durationSeconds: 300,
          limitSeconds: 600,
          answers: const [
            ExamAnswer(questionId: 'ws-rf-001', selected: [2], correct: true),
          ],
        ),
      ],
      settings: Settings(examDate: DateTime(2027, 5, 4), reminderEnabled: true),
    );
    final restored = AppData.fromJson(data.toJson());
    expect(restored.cards['ap1-osi-001']!.due, data.cards['ap1-osi-001']!.due);
    expect(restored.days['2026-12-10']!.seconds, 420);
    expect(restored.exams.single.percent, 100);
    expect(restored.settings.examDate, DateTime(2027, 5, 4));
    expect(restored.settings.reminderEnabled, isTrue);
  });
}
