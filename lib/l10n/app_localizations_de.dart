// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get back => 'Zurück';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get close => 'Schließen';

  @override
  String get done => 'Fertig';

  @override
  String get next => 'Weiter';

  @override
  String get undo => 'Rückgängig';

  @override
  String get delete => 'Löschen';

  @override
  String percent({required Object value}) {
    return '$value %';
  }

  @override
  String clockTime({required Object time}) {
    return '$time Uhr';
  }

  @override
  String daysCount({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String progressSecure({required Object n}) {
    return '$n sicher';
  }

  @override
  String progressLearning({required Object n}) {
    return '$n in Arbeit';
  }

  @override
  String progressFresh({required Object n}) {
    return '$n neu';
  }

  @override
  String progressSummary({
    required Object secure,
    required Object learning,
    required Object fresh,
  }) {
    return '$secure sicher · $learning in Arbeit · $fresh neu';
  }

  @override
  String progressSummarySemantic({
    required Object secure,
    required Object learning,
    required Object fresh,
  }) {
    return '$secure sicher, $learning in Arbeit, $fresh neu';
  }

  @override
  String get masteryFresh => 'neu';

  @override
  String get masteryLearning => 'in Arbeit';

  @override
  String get masterySecure => 'sicher';

  @override
  String get tabHome => 'Start';

  @override
  String get tabTopics => 'Themen';

  @override
  String get tabStats => 'Statistik';

  @override
  String get tabSettings => 'Einstellungen';

  @override
  String get searchHint => 'Thema oder Frage suchen';

  @override
  String get searchClear => 'Suche leeren';

  @override
  String get today => 'Heute';

  @override
  String get subjects => 'Fächer';

  @override
  String percentOverall({required Object value}) {
    return '$value % gesamt';
  }

  @override
  String get practice => 'Üben';

  @override
  String get mistakesTitle => 'Fehlerliste';

  @override
  String homeMistakesDetail({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fragen zuletzt falsch beantwortet',
      one: '1 Frage zuletzt falsch beantwortet',
      zero: 'Keine offenen Fehler',
    );
    return '$_temp0';
  }

  @override
  String get mockExam => 'Testprüfung';

  @override
  String get homeExamDetail => 'Auflösung und Note erst nach der Abgabe';

  @override
  String get examHistory => 'Prüfungsverlauf';

  @override
  String homeHistoryDetail({required num n, required Object percent}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Testprüfungen, zuletzt $percent %',
      one: '1 Testprüfung, zuletzt $percent %',
      zero: 'Noch keine Testprüfung abgegeben',
    );
    return '$_temp0';
  }

  @override
  String streakChipSemantic({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '1 Tag',
    );
    return 'Streak: $_temp0. Details anzeigen';
  }

  @override
  String get streakStatusReached =>
      'Heute zählt bereits. Morgen geht es weiter.';

  @override
  String streakStatusAtRisk({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fragen',
      one: '1 Frage',
    );
    return 'Noch $_temp0 beantworten, sonst endet die Streak heute.';
  }

  @override
  String streakStatusStart({required Object n}) {
    return 'Beantworte heute $n Fragen, um eine Streak zu starten.';
  }

  @override
  String get streakInARow => 'in Folge gelernt';

  @override
  String get answeredToday => 'Heute beantwortet';

  @override
  String ofGoalQuestions({required Object n, required Object goal}) {
    return '$n von $goal Fragen';
  }

  @override
  String get longestStreakLabel => 'Längste Streak';

  @override
  String streakRule({required Object n}) {
    return 'Ein Tag zählt, sobald du mindestens $n Fragen beantwortet hast.';
  }

  @override
  String get dayGoalReached => 'Ziel erreicht';

  @override
  String get dayStarted => 'angefangen';

  @override
  String get dayNotStudied => 'nicht gelernt';

  @override
  String get dailyGoalReached => 'Tagesziel erreicht';

  @override
  String get streakStartsToday =>
      'Deine Streak startet heute. Morgen geht es weiter.';

  @override
  String streakStandsAt({required Object n}) {
    return 'Deine Streak steht bei $n Tagen.';
  }

  @override
  String questionsLeft({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fragen',
      one: '1 Frage',
    );
    return 'Noch $_temp0';
  }

  @override
  String get thenDayCounts => 'Dann zählt der Tag für deine Streak.';

  @override
  String studyQuestions({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fragen lernen',
      one: '1 Frage lernen',
    );
    return '$_temp0';
  }

  @override
  String get allReviewedPracticeTopic => 'Für heute erledigt. Thema üben';

  @override
  String subjectPercentSemantic({
    required Object name,
    required Object percent,
  }) {
    return '$name, $percent Prozent';
  }

  @override
  String get examPast => 'Dein Prüfungstermin liegt in der Vergangenheit.';

  @override
  String get examToday => 'Heute ist Prüfung. Viel Erfolg!';

  @override
  String get examTomorrow => 'Morgen ist Prüfung.';

  @override
  String examInDays({required Object days}) {
    return 'Noch $days Tage bis zur Prüfung';
  }

  @override
  String get dailyGoalDone => 'Tagesziel geschafft!';

  @override
  String streakLabel({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '1 Tag',
    );
    return 'Streak: $_temp0';
  }

  @override
  String daysInARow({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tage in Folge',
      one: 'Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String get streakMilestone3 => 'Drei Tage am Stück. Die Flamme wächst.';

  @override
  String get streakMilestone7 => 'Eine ganze Woche am Stück!';

  @override
  String get streakMilestone14 => 'Zwei Wochen am Stück!';

  @override
  String get streakMilestone30 => 'Ein ganzer Monat am Stück!';

  @override
  String streakMilestoneDays({required Object n}) {
    return '$n Tage am Stück!';
  }

  @override
  String get streakMilestone365 => 'Ein ganzes Jahr am Stück!';

  @override
  String get streakRecord => 'Neuer Rekord: deine längste Streak bisher!';

  @override
  String get backupCopied =>
      'Sicherung kopiert. Füge sie in eine Notiz oder Mail ein.';

  @override
  String get clipboardEmpty => 'Die Zwischenablage enthält keinen Text.';

  @override
  String get backupRestoreTitle => 'Sicherung einspielen?';

  @override
  String backupRestoreBody({
    required Object cards,
    required Object exams,
    required Object days,
  }) {
    return 'Die Sicherung enthält $cards gelernte Fragen, $exams Testprüfungen und $days Lerntage.\n\nDeine jetzigen Daten auf diesem Gerät werden damit ersetzt. Das lässt sich nicht rückgängig machen.';
  }

  @override
  String backupRestoreBodyDated({
    required Object date,
    required Object cards,
    required Object exams,
    required Object days,
  }) {
    return 'Die Sicherung vom $date enthält $cards gelernte Fragen, $exams Testprüfungen und $days Lerntage.\n\nDeine jetzigen Daten auf diesem Gerät werden damit ersetzt. Das lässt sich nicht rückgängig machen.';
  }

  @override
  String get replace => 'Ersetzen';

  @override
  String get backupRestored => 'Sicherung eingespielt';

  @override
  String get backupTitle => 'Datensicherung';

  @override
  String get backupIntro =>
      'Dein Fortschritt liegt nur auf diesem Gerät. Mit einer Sicherung nimmst du ihn auf ein anderes Gerät oder in den Browser mit.';

  @override
  String get exportTitle => 'Exportieren';

  @override
  String get importTitle => 'Importieren';

  @override
  String backupSummary({
    required Object cards,
    required Object exams,
    required Object days,
  }) {
    return '$cards gelernte Fragen · $exams Testprüfungen · $days Lerntage';
  }

  @override
  String get backupExportHint =>
      'Die Sicherung ist ein Text. Er wird in die Zwischenablage kopiert; füge ihn in eine Notiz, Datei oder Mail an dich selbst ein.';

  @override
  String get backupCopy => 'Sicherung kopieren';

  @override
  String get backupPasteHint => 'Text der Sicherung hier einfügen';

  @override
  String get paste => 'Einfügen';

  @override
  String get backupRestore => 'Sicherung einspielen';

  @override
  String get backupErrorEmpty => 'Das Feld ist leer.';

  @override
  String get backupErrorIncomplete =>
      'Der Text ist keine vollständige Sicherung. Wurde er ganz kopiert?';

  @override
  String get backupErrorForeign =>
      'Der Text stammt nicht aus einer Sicherung von FIAE Trainer.';

  @override
  String get backupErrorNewer =>
      'Die Sicherung stammt aus einer neueren Version der App.';

  @override
  String get backupErrorNoData => 'Die Sicherung enthält keine Daten.';

  @override
  String get backupErrorCorrupt => 'Die Daten der Sicherung sind beschädigt.';

  @override
  String get noOpenMistakes => 'Keine offenen Fehler';

  @override
  String get mistakesEmptyBody =>
      'Falsch beantwortete Fragen landen hier, bis du sie zweimal richtig beantwortet hast. Du kannst Fragen auch in der Themenübersicht über das Menü einer Frage aufnehmen.';

  @override
  String openQuestions({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n offene Fragen',
      one: '1 offene Frage',
    );
    return '$_temp0';
  }

  @override
  String get mistakesHint =>
      'Eine Frage verschwindet, sobald du sie zweimal richtig beantwortet hast. Tippe eine Frage an, um sie von Hand zu entfernen.';

  @override
  String get mistakeRemoved => 'Aus der Fehlerliste entfernt';

  @override
  String get mistakeAdded => 'Zur Fehlerliste hinzugefügt';

  @override
  String get removeFromMistakes => 'Aus der Fehlerliste entfernen';

  @override
  String get addToMistakes => 'Zur Fehlerliste hinzufügen';

  @override
  String reviewMistakes({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fehler wiederholen',
      one: '1 Fehler wiederholen',
    );
    return '$_temp0';
  }

  @override
  String answerSemantic({required Object letter}) {
    return 'Antwort $letter';
  }

  @override
  String get instructionMultiple => 'Mehrere Antworten sind richtig';

  @override
  String get instructionNumber => 'Gib das Ergebnis als Zahl ein';

  @override
  String get instructionOrder =>
      'Ziehe die Einträge in die richtige Reihenfolge';

  @override
  String get instructionMatch => 'Ordne jedem Eintrag das Passende zu';

  @override
  String get feedbackCorrect => 'Richtig';

  @override
  String get feedbackUnanswered => 'Nicht beantwortet';

  @override
  String get feedbackWrong => 'Leider falsch';

  @override
  String yourAnswerQuoted({required Object answer}) {
    return 'Deine Antwort „$answer“';
  }

  @override
  String get correctIs => 'Richtig ist';

  @override
  String get whyIsThat => 'WARUM IST DAS SO?';

  @override
  String get numberHint => 'Zahl';

  @override
  String matchSemantic({required Object item}) {
    return 'Zuordnung für $item';
  }

  @override
  String get select => 'Auswählen';

  @override
  String correctValue({required Object value}) {
    return 'Richtig: $value';
  }

  @override
  String get whatMatches => 'Was passt zu';

  @override
  String get alreadyAssigned => 'bereits zugeordnet';

  @override
  String get nothingAssigned => 'nichts zugeordnet';

  @override
  String get examDate => 'Prüfungstermin';

  @override
  String get notificationsBlockedLater =>
      'Benachrichtigungen sind gesperrt. Du kannst sie später in den Systemeinstellungen erlauben.';

  @override
  String get reminderTime => 'Uhrzeit der Erinnerung';

  @override
  String get welcome => 'Willkommen';

  @override
  String get welcomeIntro =>
      'FIAE Trainer fragt dich jeden Tag ein paar Minuten ab und wiederholt, was noch nicht sitzt. Zwei Angaben helfen dabei. Beide sind freiwillig.';

  @override
  String get setDate => 'Termin festlegen';

  @override
  String get welcomeExamSubtitle =>
      'Wiederholungen werden bis dahin eingeplant';

  @override
  String get reminder => 'Erinnerung';

  @override
  String get remindDaily => 'Täglich erinnern';

  @override
  String get welcomeReminderSubtitle => 'Nur solange das Tagesziel offen ist';

  @override
  String get notAvailableOnDevice => 'Auf diesem Gerät nicht verfügbar';

  @override
  String get time => 'Uhrzeit';

  @override
  String get getStarted => 'Loslegen';

  @override
  String get skip => 'Überspringen';

  @override
  String get notificationsBlockedSettings =>
      'Benachrichtigungen sind für FIAE Trainer gesperrt. Erlaube sie in den Systemeinstellungen.';

  @override
  String get resetTitle => 'Fortschritt zurücksetzen?';

  @override
  String get resetBody =>
      'Lernstände, Streak, Statistik und Testergebnisse werden gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get resetDone => 'Fortschritt zurückgesetzt';

  @override
  String get groupLearning => 'Lernen';

  @override
  String get notSet => 'Nicht festgelegt';

  @override
  String get removeExamDate => 'Prüfungstermin entfernen';

  @override
  String get newPerDay => 'Neue Fragen pro Tag';

  @override
  String get newPerDaySubtitle => 'Im Modus „Heute fällig“';

  @override
  String get studyReminder => 'Lern-Erinnerung';

  @override
  String get reminderSubtitle => 'Täglich, solange das Tagesziel offen ist';

  @override
  String get sounds => 'Töne';

  @override
  String get soundsSubtitle => 'Beim Antworten und am Ende einer Runde';

  @override
  String get appearance => 'Darstellung';

  @override
  String get data => 'Daten';

  @override
  String get backupSubtitle => 'Fortschritt exportieren oder importieren';

  @override
  String get resetProgress => 'Fortschritt zurücksetzen';

  @override
  String get resetSubtitle => 'Löscht Lernstände, Statistik und Testergebnisse';

  @override
  String get less => 'Weniger';

  @override
  String get more => 'Mehr';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String themeSemantic({required Object label}) {
    return 'Design $label';
  }

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'System';

  @override
  String categoryIn({required Object subject}) {
    return 'Kategorie in $subject';
  }

  @override
  String get nothingFound => 'Nichts gefunden';

  @override
  String get nothingFoundHint =>
      'Versuch es mit einem anderen Begriff, zum Beispiel „SQL“ oder „Kündigung“.';

  @override
  String get questions => 'Fragen';

  @override
  String shareOfFinalGrade({required Object weight}) {
    return '$weight % der Abschlussnote';
  }

  @override
  String examMinutes({required Object minutes}) {
    return '$minutes Minuten Prüfung';
  }

  @override
  String get learningProgress => 'Lernfortschritt';

  @override
  String get practiceSubject => 'Fach üben';

  @override
  String get categories => 'Kategorien';

  @override
  String questionsAndPercent({required Object n, required Object percent}) {
    return '$n Fragen · $percent %';
  }

  @override
  String practiceItemSemantic({required Object name}) {
    return '$name üben';
  }

  @override
  String questionsAndSecure({required Object n, required Object secure}) {
    return '$n Fragen · $secure sicher';
  }

  @override
  String get startQuiz => 'Quiz starten';

  @override
  String get typeSingle => 'Auswahl';

  @override
  String get typeMultiple => 'Mehrfachauswahl';

  @override
  String get typeNumber => 'Zahl';

  @override
  String get typeOrder => 'Reihenfolge';

  @override
  String get typeMatch => 'Zuordnung';

  @override
  String get notesCollapse => 'Spickzettel zuklappen';

  @override
  String get notesExpand => 'Spickzettel öffnen';

  @override
  String get studyNotes => 'Spickzettel';

  @override
  String notesCount({required Object n}) {
    return '$n Merksätze zum Nachlesen';
  }

  @override
  String get dueToday => 'Heute fällig';

  @override
  String get endSession => 'Sitzung beenden';

  @override
  String get endSessionTitle => 'Sitzung beenden?';

  @override
  String get endSessionBody =>
      'Bereits beantwortete Fragen bleiben gespeichert. Offene Fragen dieser Runde entfallen.';

  @override
  String get endSessionConfirm => 'Beenden';

  @override
  String get keepStudying => 'Weiterlernen';

  @override
  String get previousQuestion => 'Vorherige Frage';

  @override
  String get repetition => 'Wiederholung';

  @override
  String get summary => 'Auswertung';

  @override
  String get check => 'Prüfen';

  @override
  String get comesBackSooner => 'Kommt früher wieder';

  @override
  String get wasUnsure => 'War unsicher';

  @override
  String get mistakesCleared => 'Fehlerliste abgearbeitet';

  @override
  String get allReviewedToday => 'Für heute ist alles wiederholt';

  @override
  String get noMistakesLeft => 'Es sind keine Fehler mehr offen.';

  @override
  String get newQuestionsTomorrow =>
      'Neue Fragen gibt es morgen wieder. Du kannst jederzeit ein Thema gezielt üben.';

  @override
  String get toTopics => 'Zu den Themen';

  @override
  String studiedTodayOf({required Object n, required Object goal}) {
    return 'Heute beantwortet: $n von $goal Fragen';
  }

  @override
  String get correctLower => 'richtig';

  @override
  String get allCorrect => 'Alles richtig';

  @override
  String get wellDone => 'Gut gemacht';

  @override
  String get keepGoing => 'Dranbleiben lohnt sich';

  @override
  String sessionSummary({required Object title, required Object duration}) {
    return '$title · $duration gelernt';
  }

  @override
  String questionsToGoal({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fragen',
      one: '1 Frage',
    );
    return 'Noch $_temp0 bis zum Tagesziel';
  }

  @override
  String get forReview => 'Zum Nachlesen';

  @override
  String get anotherRound => 'Noch eine Runde';

  @override
  String get yourAnswer => 'Deine Antwort';

  @override
  String get correctSolution => 'Richtige Lösung';

  @override
  String get correctlyChosen => 'Richtig gewählt';

  @override
  String get correctAnswer => 'Richtige Antwort';

  @override
  String get statsTitle => 'Statistik';

  @override
  String get totalStudyTime => 'Lernzeit gesamt';

  @override
  String get currentStreakLabel => 'Aktuelle Streak';

  @override
  String get answers => 'Antworten';

  @override
  String get accuracy => 'Trefferquote';

  @override
  String studyDays({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Lerntage',
      one: 'Lerntag',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Letzte 7 Tage';

  @override
  String get timeByCategory => 'Lernzeit nach Kategorie';

  @override
  String get inLast7Days => 'in den letzten 7 Tagen';

  @override
  String reachedOf7({required Object n}) {
    return '$n von 7 Tagen';
  }

  @override
  String get dailyGoalOpen => 'Tagesziel offen';

  @override
  String get numbersMinutesPerDay => 'Zahlen: Minuten pro Tag';

  @override
  String get notStudiedYet => 'noch nicht gelernt';

  @override
  String percentCorrect({required Object value}) {
    return '$value % richtig';
  }

  @override
  String get allSubjects => 'Alle Fächer';

  @override
  String get subject => 'Fach';

  @override
  String get examLength => 'Umfang';

  @override
  String nQuestions({required Object n}) {
    return '$n Fragen';
  }

  @override
  String examRuleQuestions({required Object count}) {
    return '$count Fragen aus allen Kategorien';
  }

  @override
  String examRuleQuestionsLimited({required Object count}) {
    return '$count Fragen aus allen Kategorien (mehr gibt es in diesem Fach noch nicht)';
  }

  @override
  String examRuleTime({required Object count}) {
    return '$count Minuten Zeit';
  }

  @override
  String get examRuleNoFeedback => 'Keine Auflösung während der Prüfung';

  @override
  String get examRuleGrade => 'Note nach dem IHK-Schlüssel, bestanden ab 50 %';

  @override
  String get startExam => 'Prüfung starten';

  @override
  String get latestResults => 'Letzte Ergebnisse';

  @override
  String get viewHistory => 'Verlauf ansehen';

  @override
  String correctOf({required Object correct, required Object total}) {
    return '$correct von $total richtig';
  }

  @override
  String get submitExamTitle => 'Prüfung abgeben?';

  @override
  String get submitAllAnswered =>
      'Du hast alle Fragen beantwortet. Nach der Abgabe kannst du nichts mehr ändern.';

  @override
  String submitOpen({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fragen sind noch offen und zählen als falsch.',
      one: 'Eine Frage ist noch offen und zählt als falsch.',
    );
    return '$_temp0';
  }

  @override
  String get continueEditing => 'Weiter bearbeiten';

  @override
  String get submit => 'Abgeben';

  @override
  String get cancelExamTitle => 'Prüfung abbrechen?';

  @override
  String get cancelExamBody =>
      'Deine Antworten werden verworfen und es gibt kein Ergebnis.';

  @override
  String get cancelExam => 'Abbrechen';

  @override
  String get cancelExamTooltip => 'Prüfung abbrechen';

  @override
  String get overview => 'Übersicht';

  @override
  String examOverviewStatus({
    required Object answered,
    required Object total,
    required Object flagged,
  }) {
    return '$answered von $total beantwortet · $flagged markiert';
  }

  @override
  String get noQuestionsForSelection =>
      'Für diese Auswahl gibt es noch keine Fragen.';

  @override
  String questionOf({required Object n, required Object total}) {
    return 'Frage $n von $total';
  }

  @override
  String get overviewTooltip => 'Übersicht aller Fragen';

  @override
  String get unflag => 'Markierung entfernen';

  @override
  String get flagQuestion => 'Frage markieren';

  @override
  String get flagged => 'Markiert';

  @override
  String get flag => 'Markieren';

  @override
  String questionNumber({required Object n}) {
    return 'Frage $n';
  }

  @override
  String get answeredLower => 'beantwortet';

  @override
  String get openLower => 'offen';

  @override
  String get flaggedLower => 'markiert';

  @override
  String get result => 'Ergebnis';

  @override
  String get resultGone => 'Dieses Ergebnis gibt es nicht mehr.';

  @override
  String get grade => 'Note';

  @override
  String get passed => 'Bestanden';

  @override
  String get notPassed => 'Nicht bestanden';

  @override
  String examResultDetail({
    required Object correct,
    required Object total,
    required Object time,
    required Object limit,
  }) {
    return '$correct von $total richtig · $time von $limit Minuten';
  }

  @override
  String get byCategory => 'Nach Kategorie';

  @override
  String get allQuestions => 'Alle Fragen';

  @override
  String get onlyWrong => 'Nur falsche';

  @override
  String get noWrongAnswers => 'Keine falschen Antworten. Stark!';

  @override
  String get gradeVeryGood => 'sehr gut';

  @override
  String get gradeGood => 'gut';

  @override
  String get gradeSatisfactory => 'befriedigend';

  @override
  String get gradeSufficient => 'ausreichend';

  @override
  String get gradePoor => 'mangelhaft';

  @override
  String get gradeInsufficient => 'ungenügend';

  @override
  String get noExamYet => 'Noch keine Testprüfung';

  @override
  String get noExamYetBody =>
      'Nach deiner ersten Testprüfung siehst du hier, wie sich deine Ergebnisse entwickeln.';

  @override
  String get startMockExam => 'Testprüfung starten';

  @override
  String get exams => 'Prüfungen';

  @override
  String get average => 'Durchschnitt';

  @override
  String get best => 'Bestwert';

  @override
  String get passedLower => 'bestanden';

  @override
  String get history => 'Verlauf';

  @override
  String historyAllExams({required Object n}) {
    return 'Alle $n Prüfungen, älteste links. Ab 50 % ist bestanden.';
  }

  @override
  String historyRecentExams({required Object n}) {
    return 'Die letzten $n Prüfungen, älteste links. Ab 50 % ist bestanden.';
  }

  @override
  String get allResults => 'Alle Ergebnisse';

  @override
  String get swipeToDelete => 'Zum Löschen ein Ergebnis nach links wischen.';

  @override
  String get deleteResultTitle => 'Ergebnis löschen?';

  @override
  String deleteResultBody({required Object title, required Object percent}) {
    return '$title, $percent %. Dein Lernstand bleibt erhalten.';
  }

  @override
  String reminderStreakTitle({required Object streak}) {
    return 'Deine $streak-Tage-Streak wartet';
  }

  @override
  String get reminderDefaultTitle => 'Zeit für eine Runde FIAE';

  @override
  String reminderStreakBody({required Object n}) {
    return '$n Fragen beantworten und die Serie läuft weiter.';
  }

  @override
  String get reminderDefaultBody =>
      'Eine kurze Runde reicht, um dranzubleiben.';

  @override
  String get reminderChannelDescription =>
      'Tägliche Erinnerung an die Lernrunde';

  @override
  String get instructionOpen =>
      'Offene Aufgabe: erst selbst lösen, dann mit der Musterlösung vergleichen';

  @override
  String get openAnswerHint =>
      'Deine Antwort (freiwillig). Du kannst auch auf Papier schreiben.';

  @override
  String get selfNone => 'Nicht gewusst';

  @override
  String get selfPartly => 'Teilweise';

  @override
  String get selfSolved => 'Gewusst';

  @override
  String get selfEasy => 'Leicht';

  @override
  String selfRatedAs({required Object rating}) {
    return 'Deine Einschätzung: $rating';
  }

  @override
  String get modelSolution => 'MUSTERLÖSUNG';

  @override
  String get keyPoints => 'DARAUF KOMMT ES AN';

  @override
  String get remark => 'ANMERKUNG';

  @override
  String get nothingNoted => 'Nichts in der App notiert';

  @override
  String get selfRatingPrompt => 'Wie gut war deine Antwort?';

  @override
  String get showSolution => 'Lösung zeigen';

  @override
  String get typeOpen => 'Offene Aufgabe';

  @override
  String get examKind => 'Art';

  @override
  String get quickTest => 'Kurztest';

  @override
  String get examSimulation => 'Prüfungssimulation';

  @override
  String simulationOf({required Object subject}) {
    return 'Simulation $subject';
  }

  @override
  String simRuleTasks({required Object points}) {
    return 'Offene Aufgaben und Fragen, zusammen $points Punkte';
  }

  @override
  String simRuleClosedOnly({required Object points}) {
    return 'Fragen aus allen Kategorien, zusammen $points Punkte';
  }

  @override
  String simRuleTime({required Object minutes}) {
    return '$minutes Minuten wie in der echten Prüfung';
  }

  @override
  String get simRuleSelf =>
      'Offene Aufgaben bewertest du nach der Abgabe selbst anhand der Musterlösung';

  @override
  String pointsOf({required Object points, required Object max}) {
    return '$points von $max Punkten';
  }

  @override
  String pointsShort({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Punkte',
      one: '1 Punkt',
    );
    return '$_temp0';
  }

  @override
  String taskNumber({required Object n}) {
    return 'Aufgabe $n';
  }

  @override
  String get gradingTitle => 'Offene Aufgaben bewerten';

  @override
  String get gradingIntro =>
      'Vergleiche deine Antworten mit der Musterlösung und schätze dich ehrlich ein. Für „Teilweise“ gibt es die halben Punkte.';

  @override
  String gradingProgress({required Object rated, required Object total}) {
    return '$rated von $total bewertet';
  }

  @override
  String get showResult => 'Auswertung anzeigen';

  @override
  String examResultPoints({
    required Object points,
    required Object max,
    required Object time,
    required Object limit,
  }) {
    return '$points von $max Punkten · $time von $limit Minuten';
  }

  @override
  String get readinessTitle => 'Prüfungsreife';

  @override
  String readinessValue({required Object percent, required Object grade}) {
    return '≈ $percent % · Note $grade';
  }

  @override
  String readinessHomeDetail({required Object coverage}) {
    return 'Prognose für heute · $coverage % des Stoffs gelernt';
  }

  @override
  String readinessNoData({required Object n}) {
    return 'Beantworte mindestens $n Fragen für eine Prognose.';
  }

  @override
  String get readinessHeadline =>
      'So viel würdest du heute voraussichtlich erreichen.';

  @override
  String readinessGrade({required Object grade, required Object label}) {
    return 'Note $grade · $label';
  }

  @override
  String get readinessCoverage => 'Stoff gelernt';

  @override
  String get readinessRetention => 'davon sitzt';

  @override
  String get readinessBySubject => 'Nach Fach';

  @override
  String get readinessSubjectNoData => 'Noch keine Prognose';

  @override
  String readinessSubjectDetail({
    required Object coverage,
    required Object retention,
  }) {
    return '$coverage % gelernt, davon sitzt $retention %';
  }

  @override
  String get readinessWeakTopics => 'Schwächste Themen';

  @override
  String readinessTopicDetail({
    required Object subject,
    required Object percent,
  }) {
    return '$subject · sitzt zu $percent %';
  }

  @override
  String get readinessNoWeak =>
      'Unter den begonnenen Themen gibt es gerade keine Schwachstelle.';

  @override
  String get readinessHowTitle => 'So wird gerechnet';

  @override
  String get readinessHowBody =>
      'Die Prognose schätzt aus deinem Lernstand, wie viele Fragen du in einer Woche noch wüsstest. Fragen, die du noch nie beantwortet hast, zählen als nicht gewusst. Die Schätzung ist deshalb vorsichtig und steigt, je mehr Stoff du lernst. Die Fächer gehen mit ihrem Anteil an der Abschlussnote ein. Es ist eine Schätzung, keine Garantie.';

  @override
  String get readinessStartSimulation => 'Prüfungssimulation starten';

  @override
  String get bookmarksTitle => 'Merkliste';

  @override
  String get bookmarkAdd => 'Auf die Merkliste setzen';

  @override
  String get bookmarkRemove => 'Von der Merkliste nehmen';

  @override
  String get bookmarksEmptyTitle => 'Noch nichts gemerkt';

  @override
  String get bookmarksEmptyBody =>
      'Setze bei einer Frage das Lesezeichen oder schreibe dir eine Notiz dazu. Beides findest du hier wieder, etwa zum Durchsehen kurz vor der Prüfung.';

  @override
  String get bookmarksHint =>
      'Fragen mit Lesezeichen oder eigener Notiz. Tippe eine Frage an, um Lösung und Notiz zu sehen.';

  @override
  String savedQuestions({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n gemerkte Fragen',
      one: '1 gemerkte Frage',
    );
    return '$_temp0';
  }

  @override
  String practiceBookmarks({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fragen mit Lesezeichen üben',
      one: '1 Frage mit Lesezeichen üben',
    );
    return '$_temp0';
  }

  @override
  String homeBookmarksDetail({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fragen gemerkt',
      one: '1 Frage gemerkt',
      zero: 'Lesezeichen und eigene Notizen',
    );
    return '$_temp0';
  }

  @override
  String get weakTrainingTitle => 'Schwächen-Training';

  @override
  String get weakTrainingUnavailable =>
      'Übt deine 3 schwächsten Themen, sobald du einige beantwortet hast';

  @override
  String get weakTrainingEmptyTitle => 'Noch keine Schwächen erkennbar';

  @override
  String get weakTrainingEmptyBody =>
      'Das Schwächen-Training sucht die drei Themen heraus, in denen das Gelernte am schlechtesten sitzt. Dafür musst du erst ein paar Themen geübt haben.';

  @override
  String get questionMenu => 'Mehr zur Frage';

  @override
  String get noteTitle => 'Meine Notiz';

  @override
  String get noteAdd => 'Notiz hinzufügen';

  @override
  String get noteEdit => 'Notiz bearbeiten';

  @override
  String get noteDelete => 'Notiz löschen';

  @override
  String get noteHint => 'Zum Beispiel: nochmal vor der Prüfung anschauen';

  @override
  String get save => 'Speichern';

  @override
  String get cheatSheet => 'Spickzettel';

  @override
  String get cheatSheetOpen => 'Spickzettel zum Thema';

  @override
  String get cheatSheetSummary => 'Merksätze, Formeln und Syntax zum Nachlesen';

  @override
  String get reportQuestion => 'Frage melden';

  @override
  String get reportLinkCopied =>
      'GitHub ließ sich nicht öffnen. Der Link zur Meldung ist in der Zwischenablage.';

  @override
  String get onMistakesList => 'Steht auf der Fehlerliste';

  @override
  String get imageZoomHint => 'Antippen zum Vergrößern';

  @override
  String widgetStreakLabel({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tage in Folge',
      one: 'Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String widgetDue({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fragen fällig',
      one: '1 Frage fällig',
      zero: 'Für heute alles erledigt',
    );
    return '$_temp0';
  }

  @override
  String get widgetOpenApp => 'App öffnen und loslegen';

  @override
  String get widgetAddTitle => 'Widget hinzufügen';

  @override
  String get widgetAddSubtitle =>
      'Streak und fällige Fragen auf dem Startbildschirm';
}
