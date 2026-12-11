import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @back.
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get close;

  /// No description provided for @done.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get done;

  /// No description provided for @next.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get next;

  /// No description provided for @undo.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get undo;

  /// No description provided for @delete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get delete;

  /// No description provided for @percent.
  ///
  /// In de, this message translates to:
  /// **'{value} %'**
  String percent({required Object value});

  /// No description provided for @clockTime.
  ///
  /// In de, this message translates to:
  /// **'{time} Uhr'**
  String clockTime({required Object time});

  /// No description provided for @daysCount.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Tag} other{{n} Tage}}'**
  String daysCount({required num n});

  /// No description provided for @progressSecure.
  ///
  /// In de, this message translates to:
  /// **'{n} sicher'**
  String progressSecure({required Object n});

  /// No description provided for @progressLearning.
  ///
  /// In de, this message translates to:
  /// **'{n} in Arbeit'**
  String progressLearning({required Object n});

  /// No description provided for @progressFresh.
  ///
  /// In de, this message translates to:
  /// **'{n} neu'**
  String progressFresh({required Object n});

  /// No description provided for @progressSummary.
  ///
  /// In de, this message translates to:
  /// **'{secure} sicher · {learning} in Arbeit · {fresh} neu'**
  String progressSummary({
    required Object secure,
    required Object learning,
    required Object fresh,
  });

  /// No description provided for @progressSummarySemantic.
  ///
  /// In de, this message translates to:
  /// **'{secure} sicher, {learning} in Arbeit, {fresh} neu'**
  String progressSummarySemantic({
    required Object secure,
    required Object learning,
    required Object fresh,
  });

  /// No description provided for @masteryFresh.
  ///
  /// In de, this message translates to:
  /// **'neu'**
  String get masteryFresh;

  /// No description provided for @masteryLearning.
  ///
  /// In de, this message translates to:
  /// **'in Arbeit'**
  String get masteryLearning;

  /// No description provided for @masterySecure.
  ///
  /// In de, this message translates to:
  /// **'sicher'**
  String get masterySecure;

  /// No description provided for @tabHome.
  ///
  /// In de, this message translates to:
  /// **'Start'**
  String get tabHome;

  /// No description provided for @tabTopics.
  ///
  /// In de, this message translates to:
  /// **'Themen'**
  String get tabTopics;

  /// No description provided for @tabStats.
  ///
  /// In de, this message translates to:
  /// **'Statistik'**
  String get tabStats;

  /// No description provided for @tabSettings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get tabSettings;

  /// No description provided for @searchHint.
  ///
  /// In de, this message translates to:
  /// **'Thema oder Frage suchen'**
  String get searchHint;

  /// No description provided for @searchClear.
  ///
  /// In de, this message translates to:
  /// **'Suche leeren'**
  String get searchClear;

  /// No description provided for @today.
  ///
  /// In de, this message translates to:
  /// **'Heute'**
  String get today;

  /// No description provided for @subjects.
  ///
  /// In de, this message translates to:
  /// **'Fächer'**
  String get subjects;

  /// No description provided for @percentOverall.
  ///
  /// In de, this message translates to:
  /// **'{value} % gesamt'**
  String percentOverall({required Object value});

  /// No description provided for @practice.
  ///
  /// In de, this message translates to:
  /// **'Üben'**
  String get practice;

  /// No description provided for @mistakesTitle.
  ///
  /// In de, this message translates to:
  /// **'Fehlerliste'**
  String get mistakesTitle;

  /// No description provided for @homeMistakesDetail.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Keine offenen Fehler} =1{1 Frage zuletzt falsch beantwortet} other{{n} Fragen zuletzt falsch beantwortet}}'**
  String homeMistakesDetail({required num n});

  /// No description provided for @mockExam.
  ///
  /// In de, this message translates to:
  /// **'Testprüfung'**
  String get mockExam;

  /// No description provided for @homeExamDetail.
  ///
  /// In de, this message translates to:
  /// **'Auflösung und Note erst nach der Abgabe'**
  String get homeExamDetail;

  /// No description provided for @examHistory.
  ///
  /// In de, this message translates to:
  /// **'Prüfungsverlauf'**
  String get examHistory;

  /// No description provided for @homeHistoryDetail.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Noch keine Testprüfung abgegeben} =1{1 Testprüfung, zuletzt {percent} %} other{{n} Testprüfungen, zuletzt {percent} %}}'**
  String homeHistoryDetail({required num n, required Object percent});

  /// No description provided for @streakChipSemantic.
  ///
  /// In de, this message translates to:
  /// **'Streak: {n, plural, =1{1 Tag} other{{n} Tage}}. Details anzeigen'**
  String streakChipSemantic({required num n});

  /// No description provided for @streakStatusReached.
  ///
  /// In de, this message translates to:
  /// **'Heute zählt bereits. Morgen geht es weiter.'**
  String get streakStatusReached;

  /// No description provided for @streakStatusAtRisk.
  ///
  /// In de, this message translates to:
  /// **'Noch {n, plural, =1{1 Frage} other{{n} Fragen}} beantworten, sonst endet die Streak heute.'**
  String streakStatusAtRisk({required num n});

  /// No description provided for @streakStatusStart.
  ///
  /// In de, this message translates to:
  /// **'Beantworte heute {n} Fragen, um eine Streak zu starten.'**
  String streakStatusStart({required Object n});

  /// No description provided for @streakInARow.
  ///
  /// In de, this message translates to:
  /// **'in Folge gelernt'**
  String get streakInARow;

  /// No description provided for @answeredToday.
  ///
  /// In de, this message translates to:
  /// **'Heute beantwortet'**
  String get answeredToday;

  /// No description provided for @ofGoalQuestions.
  ///
  /// In de, this message translates to:
  /// **'{n} von {goal} Fragen'**
  String ofGoalQuestions({required Object n, required Object goal});

  /// No description provided for @longestStreakLabel.
  ///
  /// In de, this message translates to:
  /// **'Längste Streak'**
  String get longestStreakLabel;

  /// No description provided for @streakRule.
  ///
  /// In de, this message translates to:
  /// **'Ein Tag zählt, sobald du mindestens {n} Fragen beantwortet hast.'**
  String streakRule({required Object n});

  /// No description provided for @dayGoalReached.
  ///
  /// In de, this message translates to:
  /// **'Ziel erreicht'**
  String get dayGoalReached;

  /// No description provided for @dayStarted.
  ///
  /// In de, this message translates to:
  /// **'angefangen'**
  String get dayStarted;

  /// No description provided for @dayNotStudied.
  ///
  /// In de, this message translates to:
  /// **'nicht gelernt'**
  String get dayNotStudied;

  /// No description provided for @dailyGoalReached.
  ///
  /// In de, this message translates to:
  /// **'Tagesziel erreicht'**
  String get dailyGoalReached;

  /// No description provided for @streakStartsToday.
  ///
  /// In de, this message translates to:
  /// **'Deine Streak startet heute. Morgen geht es weiter.'**
  String get streakStartsToday;

  /// No description provided for @streakStandsAt.
  ///
  /// In de, this message translates to:
  /// **'Deine Streak steht bei {n} Tagen.'**
  String streakStandsAt({required Object n});

  /// No description provided for @questionsLeft.
  ///
  /// In de, this message translates to:
  /// **'Noch {n, plural, =1{1 Frage} other{{n} Fragen}}'**
  String questionsLeft({required num n});

  /// No description provided for @thenDayCounts.
  ///
  /// In de, this message translates to:
  /// **'Dann zählt der Tag für deine Streak.'**
  String get thenDayCounts;

  /// No description provided for @studyQuestions.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Frage lernen} other{{n} Fragen lernen}}'**
  String studyQuestions({required num n});

  /// No description provided for @allReviewedPracticeTopic.
  ///
  /// In de, this message translates to:
  /// **'Für heute erledigt. Thema üben'**
  String get allReviewedPracticeTopic;

  /// No description provided for @subjectPercentSemantic.
  ///
  /// In de, this message translates to:
  /// **'{name}, {percent} Prozent'**
  String subjectPercentSemantic({
    required Object name,
    required Object percent,
  });

  /// No description provided for @examPast.
  ///
  /// In de, this message translates to:
  /// **'Dein Prüfungstermin liegt in der Vergangenheit.'**
  String get examPast;

  /// No description provided for @examToday.
  ///
  /// In de, this message translates to:
  /// **'Heute ist Prüfung. Viel Erfolg!'**
  String get examToday;

  /// No description provided for @examTomorrow.
  ///
  /// In de, this message translates to:
  /// **'Morgen ist Prüfung.'**
  String get examTomorrow;

  /// No description provided for @examInDays.
  ///
  /// In de, this message translates to:
  /// **'Noch {days} Tage bis zur Prüfung'**
  String examInDays({required Object days});

  /// No description provided for @dailyGoalDone.
  ///
  /// In de, this message translates to:
  /// **'Tagesziel geschafft!'**
  String get dailyGoalDone;

  /// No description provided for @streakLabel.
  ///
  /// In de, this message translates to:
  /// **'Streak: {n, plural, =1{1 Tag} other{{n} Tage}}'**
  String streakLabel({required num n});

  /// No description provided for @daysInARow.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Tag in Folge} other{Tage in Folge}}'**
  String daysInARow({required num n});

  /// No description provided for @streakMilestone3.
  ///
  /// In de, this message translates to:
  /// **'Drei Tage am Stück. Die Flamme wächst.'**
  String get streakMilestone3;

  /// No description provided for @streakMilestone7.
  ///
  /// In de, this message translates to:
  /// **'Eine ganze Woche am Stück!'**
  String get streakMilestone7;

  /// No description provided for @streakMilestone14.
  ///
  /// In de, this message translates to:
  /// **'Zwei Wochen am Stück!'**
  String get streakMilestone14;

  /// No description provided for @streakMilestone30.
  ///
  /// In de, this message translates to:
  /// **'Ein ganzer Monat am Stück!'**
  String get streakMilestone30;

  /// No description provided for @streakMilestoneDays.
  ///
  /// In de, this message translates to:
  /// **'{n} Tage am Stück!'**
  String streakMilestoneDays({required Object n});

  /// No description provided for @streakMilestone365.
  ///
  /// In de, this message translates to:
  /// **'Ein ganzes Jahr am Stück!'**
  String get streakMilestone365;

  /// No description provided for @streakRecord.
  ///
  /// In de, this message translates to:
  /// **'Neuer Rekord: deine längste Streak bisher!'**
  String get streakRecord;

  /// No description provided for @backupCopied.
  ///
  /// In de, this message translates to:
  /// **'Sicherung kopiert. Füge sie in eine Notiz oder Mail ein.'**
  String get backupCopied;

  /// No description provided for @clipboardEmpty.
  ///
  /// In de, this message translates to:
  /// **'Die Zwischenablage enthält keinen Text.'**
  String get clipboardEmpty;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In de, this message translates to:
  /// **'Sicherung einspielen?'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreBody.
  ///
  /// In de, this message translates to:
  /// **'Die Sicherung enthält {cards} gelernte Fragen, {exams} Testprüfungen und {days} Lerntage.\n\nDeine jetzigen Daten auf diesem Gerät werden damit ersetzt. Das lässt sich nicht rückgängig machen.'**
  String backupRestoreBody({
    required Object cards,
    required Object exams,
    required Object days,
  });

  /// No description provided for @backupRestoreBodyDated.
  ///
  /// In de, this message translates to:
  /// **'Die Sicherung vom {date} enthält {cards} gelernte Fragen, {exams} Testprüfungen und {days} Lerntage.\n\nDeine jetzigen Daten auf diesem Gerät werden damit ersetzt. Das lässt sich nicht rückgängig machen.'**
  String backupRestoreBodyDated({
    required Object date,
    required Object cards,
    required Object exams,
    required Object days,
  });

  /// No description provided for @replace.
  ///
  /// In de, this message translates to:
  /// **'Ersetzen'**
  String get replace;

  /// No description provided for @backupRestored.
  ///
  /// In de, this message translates to:
  /// **'Sicherung eingespielt'**
  String get backupRestored;

  /// No description provided for @backupTitle.
  ///
  /// In de, this message translates to:
  /// **'Datensicherung'**
  String get backupTitle;

  /// No description provided for @backupIntro.
  ///
  /// In de, this message translates to:
  /// **'Dein Fortschritt liegt nur auf diesem Gerät. Mit einer Sicherung nimmst du ihn auf ein anderes Gerät oder in den Browser mit.'**
  String get backupIntro;

  /// No description provided for @exportTitle.
  ///
  /// In de, this message translates to:
  /// **'Exportieren'**
  String get exportTitle;

  /// No description provided for @importTitle.
  ///
  /// In de, this message translates to:
  /// **'Importieren'**
  String get importTitle;

  /// No description provided for @backupSummary.
  ///
  /// In de, this message translates to:
  /// **'{cards} gelernte Fragen · {exams} Testprüfungen · {days} Lerntage'**
  String backupSummary({
    required Object cards,
    required Object exams,
    required Object days,
  });

  /// No description provided for @backupExportHint.
  ///
  /// In de, this message translates to:
  /// **'Die Sicherung ist ein Text. Er wird in die Zwischenablage kopiert; füge ihn in eine Notiz, Datei oder Mail an dich selbst ein.'**
  String get backupExportHint;

  /// No description provided for @backupCopy.
  ///
  /// In de, this message translates to:
  /// **'Sicherung kopieren'**
  String get backupCopy;

  /// No description provided for @backupPasteHint.
  ///
  /// In de, this message translates to:
  /// **'Text der Sicherung hier einfügen'**
  String get backupPasteHint;

  /// No description provided for @paste.
  ///
  /// In de, this message translates to:
  /// **'Einfügen'**
  String get paste;

  /// No description provided for @backupRestore.
  ///
  /// In de, this message translates to:
  /// **'Sicherung einspielen'**
  String get backupRestore;

  /// No description provided for @backupErrorEmpty.
  ///
  /// In de, this message translates to:
  /// **'Das Feld ist leer.'**
  String get backupErrorEmpty;

  /// No description provided for @backupErrorIncomplete.
  ///
  /// In de, this message translates to:
  /// **'Der Text ist keine vollständige Sicherung. Wurde er ganz kopiert?'**
  String get backupErrorIncomplete;

  /// No description provided for @backupErrorForeign.
  ///
  /// In de, this message translates to:
  /// **'Der Text stammt nicht aus einer Sicherung von FIAE Trainer.'**
  String get backupErrorForeign;

  /// No description provided for @backupErrorNewer.
  ///
  /// In de, this message translates to:
  /// **'Die Sicherung stammt aus einer neueren Version der App.'**
  String get backupErrorNewer;

  /// No description provided for @backupErrorNoData.
  ///
  /// In de, this message translates to:
  /// **'Die Sicherung enthält keine Daten.'**
  String get backupErrorNoData;

  /// No description provided for @backupErrorCorrupt.
  ///
  /// In de, this message translates to:
  /// **'Die Daten der Sicherung sind beschädigt.'**
  String get backupErrorCorrupt;

  /// No description provided for @noOpenMistakes.
  ///
  /// In de, this message translates to:
  /// **'Keine offenen Fehler'**
  String get noOpenMistakes;

  /// No description provided for @mistakesEmptyBody.
  ///
  /// In de, this message translates to:
  /// **'Falsch beantwortete Fragen landen hier, bis du sie zweimal richtig beantwortet hast. Du kannst Fragen auch in der Themenübersicht über das Menü einer Frage aufnehmen.'**
  String get mistakesEmptyBody;

  /// No description provided for @openQuestions.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 offene Frage} other{{n} offene Fragen}}'**
  String openQuestions({required num n});

  /// No description provided for @mistakesHint.
  ///
  /// In de, this message translates to:
  /// **'Eine Frage verschwindet, sobald du sie zweimal richtig beantwortet hast. Tippe eine Frage an, um sie von Hand zu entfernen.'**
  String get mistakesHint;

  /// No description provided for @mistakeRemoved.
  ///
  /// In de, this message translates to:
  /// **'Aus der Fehlerliste entfernt'**
  String get mistakeRemoved;

  /// No description provided for @mistakeAdded.
  ///
  /// In de, this message translates to:
  /// **'Zur Fehlerliste hinzugefügt'**
  String get mistakeAdded;

  /// No description provided for @removeFromMistakes.
  ///
  /// In de, this message translates to:
  /// **'Aus der Fehlerliste entfernen'**
  String get removeFromMistakes;

  /// No description provided for @addToMistakes.
  ///
  /// In de, this message translates to:
  /// **'Zur Fehlerliste hinzufügen'**
  String get addToMistakes;

  /// No description provided for @reviewMistakes.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Fehler wiederholen} other{{n} Fehler wiederholen}}'**
  String reviewMistakes({required num n});

  /// No description provided for @answerSemantic.
  ///
  /// In de, this message translates to:
  /// **'Antwort {letter}'**
  String answerSemantic({required Object letter});

  /// No description provided for @instructionMultiple.
  ///
  /// In de, this message translates to:
  /// **'Mehrere Antworten sind richtig'**
  String get instructionMultiple;

  /// No description provided for @instructionNumber.
  ///
  /// In de, this message translates to:
  /// **'Gib das Ergebnis als Zahl ein'**
  String get instructionNumber;

  /// No description provided for @instructionOrder.
  ///
  /// In de, this message translates to:
  /// **'Ziehe die Einträge in die richtige Reihenfolge'**
  String get instructionOrder;

  /// No description provided for @instructionMatch.
  ///
  /// In de, this message translates to:
  /// **'Ordne jedem Eintrag das Passende zu'**
  String get instructionMatch;

  /// No description provided for @feedbackCorrect.
  ///
  /// In de, this message translates to:
  /// **'Richtig'**
  String get feedbackCorrect;

  /// No description provided for @feedbackUnanswered.
  ///
  /// In de, this message translates to:
  /// **'Nicht beantwortet'**
  String get feedbackUnanswered;

  /// No description provided for @feedbackWrong.
  ///
  /// In de, this message translates to:
  /// **'Leider falsch'**
  String get feedbackWrong;

  /// No description provided for @yourAnswerQuoted.
  ///
  /// In de, this message translates to:
  /// **'Deine Antwort „{answer}“'**
  String yourAnswerQuoted({required Object answer});

  /// No description provided for @correctIs.
  ///
  /// In de, this message translates to:
  /// **'Richtig ist'**
  String get correctIs;

  /// No description provided for @whyIsThat.
  ///
  /// In de, this message translates to:
  /// **'WARUM IST DAS SO?'**
  String get whyIsThat;

  /// No description provided for @numberHint.
  ///
  /// In de, this message translates to:
  /// **'Zahl'**
  String get numberHint;

  /// No description provided for @matchSemantic.
  ///
  /// In de, this message translates to:
  /// **'Zuordnung für {item}'**
  String matchSemantic({required Object item});

  /// No description provided for @select.
  ///
  /// In de, this message translates to:
  /// **'Auswählen'**
  String get select;

  /// No description provided for @correctValue.
  ///
  /// In de, this message translates to:
  /// **'Richtig: {value}'**
  String correctValue({required Object value});

  /// No description provided for @whatMatches.
  ///
  /// In de, this message translates to:
  /// **'Was passt zu'**
  String get whatMatches;

  /// No description provided for @alreadyAssigned.
  ///
  /// In de, this message translates to:
  /// **'bereits zugeordnet'**
  String get alreadyAssigned;

  /// No description provided for @nothingAssigned.
  ///
  /// In de, this message translates to:
  /// **'nichts zugeordnet'**
  String get nothingAssigned;

  /// No description provided for @examDate.
  ///
  /// In de, this message translates to:
  /// **'Prüfungstermin'**
  String get examDate;

  /// No description provided for @notificationsBlockedLater.
  ///
  /// In de, this message translates to:
  /// **'Benachrichtigungen sind gesperrt. Du kannst sie später in den Systemeinstellungen erlauben.'**
  String get notificationsBlockedLater;

  /// No description provided for @reminderTime.
  ///
  /// In de, this message translates to:
  /// **'Uhrzeit der Erinnerung'**
  String get reminderTime;

  /// No description provided for @welcome.
  ///
  /// In de, this message translates to:
  /// **'Willkommen'**
  String get welcome;

  /// No description provided for @welcomeIntro.
  ///
  /// In de, this message translates to:
  /// **'FIAE Trainer fragt dich jeden Tag ein paar Minuten ab und wiederholt, was noch nicht sitzt. Zwei Angaben helfen dabei. Beide sind freiwillig.'**
  String get welcomeIntro;

  /// No description provided for @setDate.
  ///
  /// In de, this message translates to:
  /// **'Termin festlegen'**
  String get setDate;

  /// No description provided for @welcomeExamSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Wiederholungen werden bis dahin eingeplant'**
  String get welcomeExamSubtitle;

  /// No description provided for @reminder.
  ///
  /// In de, this message translates to:
  /// **'Erinnerung'**
  String get reminder;

  /// No description provided for @remindDaily.
  ///
  /// In de, this message translates to:
  /// **'Täglich erinnern'**
  String get remindDaily;

  /// No description provided for @welcomeReminderSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Nur solange das Tagesziel offen ist'**
  String get welcomeReminderSubtitle;

  /// No description provided for @notAvailableOnDevice.
  ///
  /// In de, this message translates to:
  /// **'Auf diesem Gerät nicht verfügbar'**
  String get notAvailableOnDevice;

  /// No description provided for @time.
  ///
  /// In de, this message translates to:
  /// **'Uhrzeit'**
  String get time;

  /// No description provided for @getStarted.
  ///
  /// In de, this message translates to:
  /// **'Loslegen'**
  String get getStarted;

  /// No description provided for @skip.
  ///
  /// In de, this message translates to:
  /// **'Überspringen'**
  String get skip;

  /// No description provided for @notificationsBlockedSettings.
  ///
  /// In de, this message translates to:
  /// **'Benachrichtigungen sind für FIAE Trainer gesperrt. Erlaube sie in den Systemeinstellungen.'**
  String get notificationsBlockedSettings;

  /// No description provided for @resetTitle.
  ///
  /// In de, this message translates to:
  /// **'Fortschritt zurücksetzen?'**
  String get resetTitle;

  /// No description provided for @resetBody.
  ///
  /// In de, this message translates to:
  /// **'Lernstände, Streak, Statistik und Testergebnisse werden gelöscht. Das lässt sich nicht rückgängig machen.'**
  String get resetBody;

  /// No description provided for @reset.
  ///
  /// In de, this message translates to:
  /// **'Zurücksetzen'**
  String get reset;

  /// No description provided for @resetDone.
  ///
  /// In de, this message translates to:
  /// **'Fortschritt zurückgesetzt'**
  String get resetDone;

  /// No description provided for @groupLearning.
  ///
  /// In de, this message translates to:
  /// **'Lernen'**
  String get groupLearning;

  /// No description provided for @notSet.
  ///
  /// In de, this message translates to:
  /// **'Nicht festgelegt'**
  String get notSet;

  /// No description provided for @removeExamDate.
  ///
  /// In de, this message translates to:
  /// **'Prüfungstermin entfernen'**
  String get removeExamDate;

  /// No description provided for @newPerDay.
  ///
  /// In de, this message translates to:
  /// **'Neue Fragen pro Tag'**
  String get newPerDay;

  /// No description provided for @newPerDaySubtitle.
  ///
  /// In de, this message translates to:
  /// **'Im Modus „Heute fällig“'**
  String get newPerDaySubtitle;

  /// No description provided for @studyReminder.
  ///
  /// In de, this message translates to:
  /// **'Lern-Erinnerung'**
  String get studyReminder;

  /// No description provided for @reminderSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Täglich, solange das Tagesziel offen ist'**
  String get reminderSubtitle;

  /// No description provided for @sounds.
  ///
  /// In de, this message translates to:
  /// **'Töne'**
  String get sounds;

  /// No description provided for @soundsSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Beim Antworten und am Ende einer Runde'**
  String get soundsSubtitle;

  /// No description provided for @appearance.
  ///
  /// In de, this message translates to:
  /// **'Darstellung'**
  String get appearance;

  /// No description provided for @data.
  ///
  /// In de, this message translates to:
  /// **'Daten'**
  String get data;

  /// No description provided for @backupSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Fortschritt exportieren oder importieren'**
  String get backupSubtitle;

  /// No description provided for @resetProgress.
  ///
  /// In de, this message translates to:
  /// **'Fortschritt zurücksetzen'**
  String get resetProgress;

  /// No description provided for @resetSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Löscht Lernstände, Statistik und Testergebnisse'**
  String get resetSubtitle;

  /// No description provided for @less.
  ///
  /// In de, this message translates to:
  /// **'Weniger'**
  String get less;

  /// No description provided for @more.
  ///
  /// In de, this message translates to:
  /// **'Mehr'**
  String get more;

  /// No description provided for @themeSystem.
  ///
  /// In de, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In de, this message translates to:
  /// **'Hell'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In de, this message translates to:
  /// **'Dunkel'**
  String get themeDark;

  /// No description provided for @themeSemantic.
  ///
  /// In de, this message translates to:
  /// **'Design {label}'**
  String themeSemantic({required Object label});

  /// No description provided for @language.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In de, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @categoryIn.
  ///
  /// In de, this message translates to:
  /// **'Kategorie in {subject}'**
  String categoryIn({required Object subject});

  /// No description provided for @nothingFound.
  ///
  /// In de, this message translates to:
  /// **'Nichts gefunden'**
  String get nothingFound;

  /// No description provided for @nothingFoundHint.
  ///
  /// In de, this message translates to:
  /// **'Versuch es mit einem anderen Begriff, zum Beispiel „SQL“ oder „Kündigung“.'**
  String get nothingFoundHint;

  /// No description provided for @questions.
  ///
  /// In de, this message translates to:
  /// **'Fragen'**
  String get questions;

  /// No description provided for @shareOfFinalGrade.
  ///
  /// In de, this message translates to:
  /// **'{weight} % der Abschlussnote'**
  String shareOfFinalGrade({required Object weight});

  /// No description provided for @examMinutes.
  ///
  /// In de, this message translates to:
  /// **'{minutes} Minuten Prüfung'**
  String examMinutes({required Object minutes});

  /// No description provided for @learningProgress.
  ///
  /// In de, this message translates to:
  /// **'Lernfortschritt'**
  String get learningProgress;

  /// No description provided for @practiceSubject.
  ///
  /// In de, this message translates to:
  /// **'Fach üben'**
  String get practiceSubject;

  /// No description provided for @categories.
  ///
  /// In de, this message translates to:
  /// **'Kategorien'**
  String get categories;

  /// No description provided for @questionsAndPercent.
  ///
  /// In de, this message translates to:
  /// **'{n} Fragen · {percent} %'**
  String questionsAndPercent({required Object n, required Object percent});

  /// No description provided for @practiceItemSemantic.
  ///
  /// In de, this message translates to:
  /// **'{name} üben'**
  String practiceItemSemantic({required Object name});

  /// No description provided for @questionsAndSecure.
  ///
  /// In de, this message translates to:
  /// **'{n} Fragen · {secure} sicher'**
  String questionsAndSecure({required Object n, required Object secure});

  /// No description provided for @startQuiz.
  ///
  /// In de, this message translates to:
  /// **'Quiz starten'**
  String get startQuiz;

  /// No description provided for @typeSingle.
  ///
  /// In de, this message translates to:
  /// **'Auswahl'**
  String get typeSingle;

  /// No description provided for @typeMultiple.
  ///
  /// In de, this message translates to:
  /// **'Mehrfachauswahl'**
  String get typeMultiple;

  /// No description provided for @typeNumber.
  ///
  /// In de, this message translates to:
  /// **'Zahl'**
  String get typeNumber;

  /// No description provided for @typeOrder.
  ///
  /// In de, this message translates to:
  /// **'Reihenfolge'**
  String get typeOrder;

  /// No description provided for @typeMatch.
  ///
  /// In de, this message translates to:
  /// **'Zuordnung'**
  String get typeMatch;

  /// No description provided for @notesCollapse.
  ///
  /// In de, this message translates to:
  /// **'Spickzettel zuklappen'**
  String get notesCollapse;

  /// No description provided for @notesExpand.
  ///
  /// In de, this message translates to:
  /// **'Spickzettel öffnen'**
  String get notesExpand;

  /// No description provided for @studyNotes.
  ///
  /// In de, this message translates to:
  /// **'Spickzettel'**
  String get studyNotes;

  /// No description provided for @notesCount.
  ///
  /// In de, this message translates to:
  /// **'{n} Merksätze zum Nachlesen'**
  String notesCount({required Object n});

  /// No description provided for @dueToday.
  ///
  /// In de, this message translates to:
  /// **'Heute fällig'**
  String get dueToday;

  /// No description provided for @endSession.
  ///
  /// In de, this message translates to:
  /// **'Sitzung beenden'**
  String get endSession;

  /// No description provided for @endSessionTitle.
  ///
  /// In de, this message translates to:
  /// **'Sitzung beenden?'**
  String get endSessionTitle;

  /// No description provided for @endSessionBody.
  ///
  /// In de, this message translates to:
  /// **'Bereits beantwortete Fragen bleiben gespeichert. Offene Fragen dieser Runde entfallen.'**
  String get endSessionBody;

  /// No description provided for @endSessionConfirm.
  ///
  /// In de, this message translates to:
  /// **'Beenden'**
  String get endSessionConfirm;

  /// No description provided for @keepStudying.
  ///
  /// In de, this message translates to:
  /// **'Weiterlernen'**
  String get keepStudying;

  /// No description provided for @previousQuestion.
  ///
  /// In de, this message translates to:
  /// **'Vorherige Frage'**
  String get previousQuestion;

  /// No description provided for @repetition.
  ///
  /// In de, this message translates to:
  /// **'Wiederholung'**
  String get repetition;

  /// No description provided for @summary.
  ///
  /// In de, this message translates to:
  /// **'Auswertung'**
  String get summary;

  /// No description provided for @check.
  ///
  /// In de, this message translates to:
  /// **'Prüfen'**
  String get check;

  /// No description provided for @comesBackSooner.
  ///
  /// In de, this message translates to:
  /// **'Kommt früher wieder'**
  String get comesBackSooner;

  /// No description provided for @wasUnsure.
  ///
  /// In de, this message translates to:
  /// **'War unsicher'**
  String get wasUnsure;

  /// No description provided for @mistakesCleared.
  ///
  /// In de, this message translates to:
  /// **'Fehlerliste abgearbeitet'**
  String get mistakesCleared;

  /// No description provided for @allReviewedToday.
  ///
  /// In de, this message translates to:
  /// **'Für heute ist alles wiederholt'**
  String get allReviewedToday;

  /// No description provided for @noMistakesLeft.
  ///
  /// In de, this message translates to:
  /// **'Es sind keine Fehler mehr offen.'**
  String get noMistakesLeft;

  /// No description provided for @newQuestionsTomorrow.
  ///
  /// In de, this message translates to:
  /// **'Neue Fragen gibt es morgen wieder. Du kannst jederzeit ein Thema gezielt üben.'**
  String get newQuestionsTomorrow;

  /// No description provided for @toTopics.
  ///
  /// In de, this message translates to:
  /// **'Zu den Themen'**
  String get toTopics;

  /// No description provided for @studiedTodayOf.
  ///
  /// In de, this message translates to:
  /// **'Heute beantwortet: {n} von {goal} Fragen'**
  String studiedTodayOf({required Object n, required Object goal});

  /// No description provided for @correctLower.
  ///
  /// In de, this message translates to:
  /// **'richtig'**
  String get correctLower;

  /// No description provided for @allCorrect.
  ///
  /// In de, this message translates to:
  /// **'Alles richtig'**
  String get allCorrect;

  /// No description provided for @wellDone.
  ///
  /// In de, this message translates to:
  /// **'Gut gemacht'**
  String get wellDone;

  /// No description provided for @keepGoing.
  ///
  /// In de, this message translates to:
  /// **'Dranbleiben lohnt sich'**
  String get keepGoing;

  /// No description provided for @sessionSummary.
  ///
  /// In de, this message translates to:
  /// **'{title} · {duration} gelernt'**
  String sessionSummary({required Object title, required Object duration});

  /// No description provided for @questionsToGoal.
  ///
  /// In de, this message translates to:
  /// **'Noch {n, plural, =1{1 Frage} other{{n} Fragen}} bis zum Tagesziel'**
  String questionsToGoal({required num n});

  /// No description provided for @forReview.
  ///
  /// In de, this message translates to:
  /// **'Zum Nachlesen'**
  String get forReview;

  /// No description provided for @anotherRound.
  ///
  /// In de, this message translates to:
  /// **'Noch eine Runde'**
  String get anotherRound;

  /// No description provided for @yourAnswer.
  ///
  /// In de, this message translates to:
  /// **'Deine Antwort'**
  String get yourAnswer;

  /// No description provided for @correctSolution.
  ///
  /// In de, this message translates to:
  /// **'Richtige Lösung'**
  String get correctSolution;

  /// No description provided for @correctlyChosen.
  ///
  /// In de, this message translates to:
  /// **'Richtig gewählt'**
  String get correctlyChosen;

  /// No description provided for @correctAnswer.
  ///
  /// In de, this message translates to:
  /// **'Richtige Antwort'**
  String get correctAnswer;

  /// No description provided for @statsTitle.
  ///
  /// In de, this message translates to:
  /// **'Statistik'**
  String get statsTitle;

  /// No description provided for @totalStudyTime.
  ///
  /// In de, this message translates to:
  /// **'Lernzeit gesamt'**
  String get totalStudyTime;

  /// No description provided for @currentStreakLabel.
  ///
  /// In de, this message translates to:
  /// **'Aktuelle Streak'**
  String get currentStreakLabel;

  /// No description provided for @answers.
  ///
  /// In de, this message translates to:
  /// **'Antworten'**
  String get answers;

  /// No description provided for @accuracy.
  ///
  /// In de, this message translates to:
  /// **'Trefferquote'**
  String get accuracy;

  /// No description provided for @studyDays.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Lerntag} other{Lerntage}}'**
  String studyDays({required num n});

  /// No description provided for @last7Days.
  ///
  /// In de, this message translates to:
  /// **'Letzte 7 Tage'**
  String get last7Days;

  /// No description provided for @timeByCategory.
  ///
  /// In de, this message translates to:
  /// **'Lernzeit nach Kategorie'**
  String get timeByCategory;

  /// No description provided for @inLast7Days.
  ///
  /// In de, this message translates to:
  /// **'in den letzten 7 Tagen'**
  String get inLast7Days;

  /// No description provided for @reachedOf7.
  ///
  /// In de, this message translates to:
  /// **'{n} von 7 Tagen'**
  String reachedOf7({required Object n});

  /// No description provided for @dailyGoalOpen.
  ///
  /// In de, this message translates to:
  /// **'Tagesziel offen'**
  String get dailyGoalOpen;

  /// No description provided for @numbersMinutesPerDay.
  ///
  /// In de, this message translates to:
  /// **'Zahlen: Minuten pro Tag'**
  String get numbersMinutesPerDay;

  /// No description provided for @notStudiedYet.
  ///
  /// In de, this message translates to:
  /// **'noch nicht gelernt'**
  String get notStudiedYet;

  /// No description provided for @percentCorrect.
  ///
  /// In de, this message translates to:
  /// **'{value} % richtig'**
  String percentCorrect({required Object value});

  /// No description provided for @allSubjects.
  ///
  /// In de, this message translates to:
  /// **'Alle Fächer'**
  String get allSubjects;

  /// No description provided for @subject.
  ///
  /// In de, this message translates to:
  /// **'Fach'**
  String get subject;

  /// No description provided for @examLength.
  ///
  /// In de, this message translates to:
  /// **'Umfang'**
  String get examLength;

  /// No description provided for @nQuestions.
  ///
  /// In de, this message translates to:
  /// **'{n} Fragen'**
  String nQuestions({required Object n});

  /// No description provided for @examRuleQuestions.
  ///
  /// In de, this message translates to:
  /// **'{count} Fragen aus allen Kategorien'**
  String examRuleQuestions({required Object count});

  /// No description provided for @examRuleQuestionsLimited.
  ///
  /// In de, this message translates to:
  /// **'{count} Fragen aus allen Kategorien (mehr gibt es in diesem Fach noch nicht)'**
  String examRuleQuestionsLimited({required Object count});

  /// No description provided for @examRuleTime.
  ///
  /// In de, this message translates to:
  /// **'{count} Minuten Zeit'**
  String examRuleTime({required Object count});

  /// No description provided for @examRuleNoFeedback.
  ///
  /// In de, this message translates to:
  /// **'Keine Auflösung während der Prüfung'**
  String get examRuleNoFeedback;

  /// No description provided for @examRuleGrade.
  ///
  /// In de, this message translates to:
  /// **'Note nach dem IHK-Schlüssel, bestanden ab 50 %'**
  String get examRuleGrade;

  /// No description provided for @startExam.
  ///
  /// In de, this message translates to:
  /// **'Prüfung starten'**
  String get startExam;

  /// No description provided for @latestResults.
  ///
  /// In de, this message translates to:
  /// **'Letzte Ergebnisse'**
  String get latestResults;

  /// No description provided for @viewHistory.
  ///
  /// In de, this message translates to:
  /// **'Verlauf ansehen'**
  String get viewHistory;

  /// No description provided for @correctOf.
  ///
  /// In de, this message translates to:
  /// **'{correct} von {total} richtig'**
  String correctOf({required Object correct, required Object total});

  /// No description provided for @submitExamTitle.
  ///
  /// In de, this message translates to:
  /// **'Prüfung abgeben?'**
  String get submitExamTitle;

  /// No description provided for @submitAllAnswered.
  ///
  /// In de, this message translates to:
  /// **'Du hast alle Fragen beantwortet. Nach der Abgabe kannst du nichts mehr ändern.'**
  String get submitAllAnswered;

  /// No description provided for @submitOpen.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Eine Frage ist noch offen und zählt als falsch.} other{{n} Fragen sind noch offen und zählen als falsch.}}'**
  String submitOpen({required num n});

  /// No description provided for @continueEditing.
  ///
  /// In de, this message translates to:
  /// **'Weiter bearbeiten'**
  String get continueEditing;

  /// No description provided for @submit.
  ///
  /// In de, this message translates to:
  /// **'Abgeben'**
  String get submit;

  /// No description provided for @cancelExamTitle.
  ///
  /// In de, this message translates to:
  /// **'Prüfung abbrechen?'**
  String get cancelExamTitle;

  /// No description provided for @cancelExamBody.
  ///
  /// In de, this message translates to:
  /// **'Deine Antworten werden verworfen und es gibt kein Ergebnis.'**
  String get cancelExamBody;

  /// No description provided for @cancelExam.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancelExam;

  /// No description provided for @cancelExamTooltip.
  ///
  /// In de, this message translates to:
  /// **'Prüfung abbrechen'**
  String get cancelExamTooltip;

  /// No description provided for @overview.
  ///
  /// In de, this message translates to:
  /// **'Übersicht'**
  String get overview;

  /// No description provided for @examOverviewStatus.
  ///
  /// In de, this message translates to:
  /// **'{answered} von {total} beantwortet · {flagged} markiert'**
  String examOverviewStatus({
    required Object answered,
    required Object total,
    required Object flagged,
  });

  /// No description provided for @noQuestionsForSelection.
  ///
  /// In de, this message translates to:
  /// **'Für diese Auswahl gibt es noch keine Fragen.'**
  String get noQuestionsForSelection;

  /// No description provided for @questionOf.
  ///
  /// In de, this message translates to:
  /// **'Frage {n} von {total}'**
  String questionOf({required Object n, required Object total});

  /// No description provided for @overviewTooltip.
  ///
  /// In de, this message translates to:
  /// **'Übersicht aller Fragen'**
  String get overviewTooltip;

  /// No description provided for @unflag.
  ///
  /// In de, this message translates to:
  /// **'Markierung entfernen'**
  String get unflag;

  /// No description provided for @flagQuestion.
  ///
  /// In de, this message translates to:
  /// **'Frage markieren'**
  String get flagQuestion;

  /// No description provided for @flagged.
  ///
  /// In de, this message translates to:
  /// **'Markiert'**
  String get flagged;

  /// No description provided for @flag.
  ///
  /// In de, this message translates to:
  /// **'Markieren'**
  String get flag;

  /// No description provided for @questionNumber.
  ///
  /// In de, this message translates to:
  /// **'Frage {n}'**
  String questionNumber({required Object n});

  /// No description provided for @answeredLower.
  ///
  /// In de, this message translates to:
  /// **'beantwortet'**
  String get answeredLower;

  /// No description provided for @openLower.
  ///
  /// In de, this message translates to:
  /// **'offen'**
  String get openLower;

  /// No description provided for @flaggedLower.
  ///
  /// In de, this message translates to:
  /// **'markiert'**
  String get flaggedLower;

  /// No description provided for @result.
  ///
  /// In de, this message translates to:
  /// **'Ergebnis'**
  String get result;

  /// No description provided for @resultGone.
  ///
  /// In de, this message translates to:
  /// **'Dieses Ergebnis gibt es nicht mehr.'**
  String get resultGone;

  /// No description provided for @grade.
  ///
  /// In de, this message translates to:
  /// **'Note'**
  String get grade;

  /// No description provided for @passed.
  ///
  /// In de, this message translates to:
  /// **'Bestanden'**
  String get passed;

  /// No description provided for @notPassed.
  ///
  /// In de, this message translates to:
  /// **'Nicht bestanden'**
  String get notPassed;

  /// No description provided for @examResultDetail.
  ///
  /// In de, this message translates to:
  /// **'{correct} von {total} richtig · {time} von {limit} Minuten'**
  String examResultDetail({
    required Object correct,
    required Object total,
    required Object time,
    required Object limit,
  });

  /// No description provided for @byCategory.
  ///
  /// In de, this message translates to:
  /// **'Nach Kategorie'**
  String get byCategory;

  /// No description provided for @allQuestions.
  ///
  /// In de, this message translates to:
  /// **'Alle Fragen'**
  String get allQuestions;

  /// No description provided for @onlyWrong.
  ///
  /// In de, this message translates to:
  /// **'Nur falsche'**
  String get onlyWrong;

  /// No description provided for @noWrongAnswers.
  ///
  /// In de, this message translates to:
  /// **'Keine falschen Antworten. Stark!'**
  String get noWrongAnswers;

  /// No description provided for @gradeVeryGood.
  ///
  /// In de, this message translates to:
  /// **'sehr gut'**
  String get gradeVeryGood;

  /// No description provided for @gradeGood.
  ///
  /// In de, this message translates to:
  /// **'gut'**
  String get gradeGood;

  /// No description provided for @gradeSatisfactory.
  ///
  /// In de, this message translates to:
  /// **'befriedigend'**
  String get gradeSatisfactory;

  /// No description provided for @gradeSufficient.
  ///
  /// In de, this message translates to:
  /// **'ausreichend'**
  String get gradeSufficient;

  /// No description provided for @gradePoor.
  ///
  /// In de, this message translates to:
  /// **'mangelhaft'**
  String get gradePoor;

  /// No description provided for @gradeInsufficient.
  ///
  /// In de, this message translates to:
  /// **'ungenügend'**
  String get gradeInsufficient;

  /// No description provided for @noExamYet.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Testprüfung'**
  String get noExamYet;

  /// No description provided for @noExamYetBody.
  ///
  /// In de, this message translates to:
  /// **'Nach deiner ersten Testprüfung siehst du hier, wie sich deine Ergebnisse entwickeln.'**
  String get noExamYetBody;

  /// No description provided for @startMockExam.
  ///
  /// In de, this message translates to:
  /// **'Testprüfung starten'**
  String get startMockExam;

  /// No description provided for @exams.
  ///
  /// In de, this message translates to:
  /// **'Prüfungen'**
  String get exams;

  /// No description provided for @average.
  ///
  /// In de, this message translates to:
  /// **'Durchschnitt'**
  String get average;

  /// No description provided for @best.
  ///
  /// In de, this message translates to:
  /// **'Bestwert'**
  String get best;

  /// No description provided for @passedLower.
  ///
  /// In de, this message translates to:
  /// **'bestanden'**
  String get passedLower;

  /// No description provided for @history.
  ///
  /// In de, this message translates to:
  /// **'Verlauf'**
  String get history;

  /// No description provided for @historyAllExams.
  ///
  /// In de, this message translates to:
  /// **'Alle {n} Prüfungen, älteste links. Ab 50 % ist bestanden.'**
  String historyAllExams({required Object n});

  /// No description provided for @historyRecentExams.
  ///
  /// In de, this message translates to:
  /// **'Die letzten {n} Prüfungen, älteste links. Ab 50 % ist bestanden.'**
  String historyRecentExams({required Object n});

  /// No description provided for @allResults.
  ///
  /// In de, this message translates to:
  /// **'Alle Ergebnisse'**
  String get allResults;

  /// No description provided for @swipeToDelete.
  ///
  /// In de, this message translates to:
  /// **'Zum Löschen ein Ergebnis nach links wischen.'**
  String get swipeToDelete;

  /// No description provided for @deleteResultTitle.
  ///
  /// In de, this message translates to:
  /// **'Ergebnis löschen?'**
  String get deleteResultTitle;

  /// No description provided for @deleteResultBody.
  ///
  /// In de, this message translates to:
  /// **'{title}, {percent} %. Dein Lernstand bleibt erhalten.'**
  String deleteResultBody({required Object title, required Object percent});

  /// No description provided for @reminderStreakTitle.
  ///
  /// In de, this message translates to:
  /// **'Deine {streak}-Tage-Streak wartet'**
  String reminderStreakTitle({required Object streak});

  /// No description provided for @reminderDefaultTitle.
  ///
  /// In de, this message translates to:
  /// **'Zeit für eine Runde FIAE'**
  String get reminderDefaultTitle;

  /// No description provided for @reminderStreakBody.
  ///
  /// In de, this message translates to:
  /// **'{n} Fragen beantworten und die Serie läuft weiter.'**
  String reminderStreakBody({required Object n});

  /// No description provided for @reminderDefaultBody.
  ///
  /// In de, this message translates to:
  /// **'Eine kurze Runde reicht, um dranzubleiben.'**
  String get reminderDefaultBody;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In de, this message translates to:
  /// **'Tägliche Erinnerung an die Lernrunde'**
  String get reminderChannelDescription;

  /// No description provided for @instructionOpen.
  ///
  /// In de, this message translates to:
  /// **'Offene Aufgabe: erst selbst lösen, dann mit der Musterlösung vergleichen'**
  String get instructionOpen;

  /// No description provided for @openAnswerHint.
  ///
  /// In de, this message translates to:
  /// **'Deine Antwort (freiwillig). Du kannst auch auf Papier schreiben.'**
  String get openAnswerHint;

  /// No description provided for @selfNone.
  ///
  /// In de, this message translates to:
  /// **'Nicht gewusst'**
  String get selfNone;

  /// No description provided for @selfPartly.
  ///
  /// In de, this message translates to:
  /// **'Teilweise'**
  String get selfPartly;

  /// No description provided for @selfSolved.
  ///
  /// In de, this message translates to:
  /// **'Gewusst'**
  String get selfSolved;

  /// No description provided for @selfEasy.
  ///
  /// In de, this message translates to:
  /// **'Leicht'**
  String get selfEasy;

  /// No description provided for @selfRatedAs.
  ///
  /// In de, this message translates to:
  /// **'Deine Einschätzung: {rating}'**
  String selfRatedAs({required Object rating});

  /// No description provided for @modelSolution.
  ///
  /// In de, this message translates to:
  /// **'MUSTERLÖSUNG'**
  String get modelSolution;

  /// No description provided for @keyPoints.
  ///
  /// In de, this message translates to:
  /// **'DARAUF KOMMT ES AN'**
  String get keyPoints;

  /// No description provided for @remark.
  ///
  /// In de, this message translates to:
  /// **'ANMERKUNG'**
  String get remark;

  /// No description provided for @nothingNoted.
  ///
  /// In de, this message translates to:
  /// **'Nichts in der App notiert'**
  String get nothingNoted;

  /// No description provided for @selfRatingPrompt.
  ///
  /// In de, this message translates to:
  /// **'Wie gut war deine Antwort?'**
  String get selfRatingPrompt;

  /// No description provided for @showSolution.
  ///
  /// In de, this message translates to:
  /// **'Lösung zeigen'**
  String get showSolution;

  /// No description provided for @typeOpen.
  ///
  /// In de, this message translates to:
  /// **'Offene Aufgabe'**
  String get typeOpen;

  /// No description provided for @examKind.
  ///
  /// In de, this message translates to:
  /// **'Art'**
  String get examKind;

  /// No description provided for @quickTest.
  ///
  /// In de, this message translates to:
  /// **'Kurztest'**
  String get quickTest;

  /// No description provided for @examSimulation.
  ///
  /// In de, this message translates to:
  /// **'Prüfungssimulation'**
  String get examSimulation;

  /// No description provided for @simulationOf.
  ///
  /// In de, this message translates to:
  /// **'Simulation {subject}'**
  String simulationOf({required Object subject});

  /// No description provided for @simRuleTasks.
  ///
  /// In de, this message translates to:
  /// **'Offene Aufgaben und Fragen, zusammen {points} Punkte'**
  String simRuleTasks({required Object points});

  /// No description provided for @simRuleClosedOnly.
  ///
  /// In de, this message translates to:
  /// **'Fragen aus allen Kategorien, zusammen {points} Punkte'**
  String simRuleClosedOnly({required Object points});

  /// No description provided for @simRuleTime.
  ///
  /// In de, this message translates to:
  /// **'{minutes} Minuten wie in der echten Prüfung'**
  String simRuleTime({required Object minutes});

  /// No description provided for @simRuleSelf.
  ///
  /// In de, this message translates to:
  /// **'Offene Aufgaben bewertest du nach der Abgabe selbst anhand der Musterlösung'**
  String get simRuleSelf;

  /// No description provided for @pointsOf.
  ///
  /// In de, this message translates to:
  /// **'{points} von {max} Punkten'**
  String pointsOf({required Object points, required Object max});

  /// No description provided for @pointsShort.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Punkt} other{{n} Punkte}}'**
  String pointsShort({required num n});

  /// No description provided for @taskNumber.
  ///
  /// In de, this message translates to:
  /// **'Aufgabe {n}'**
  String taskNumber({required Object n});

  /// No description provided for @gradingTitle.
  ///
  /// In de, this message translates to:
  /// **'Offene Aufgaben bewerten'**
  String get gradingTitle;

  /// No description provided for @gradingIntro.
  ///
  /// In de, this message translates to:
  /// **'Vergleiche deine Antworten mit der Musterlösung und schätze dich ehrlich ein. Für „Teilweise“ gibt es die halben Punkte.'**
  String get gradingIntro;

  /// No description provided for @gradingProgress.
  ///
  /// In de, this message translates to:
  /// **'{rated} von {total} bewertet'**
  String gradingProgress({required Object rated, required Object total});

  /// No description provided for @showResult.
  ///
  /// In de, this message translates to:
  /// **'Auswertung anzeigen'**
  String get showResult;

  /// No description provided for @examResultPoints.
  ///
  /// In de, this message translates to:
  /// **'{points} von {max} Punkten · {time} von {limit} Minuten'**
  String examResultPoints({
    required Object points,
    required Object max,
    required Object time,
    required Object limit,
  });

  /// No description provided for @readinessTitle.
  ///
  /// In de, this message translates to:
  /// **'Prüfungsreife'**
  String get readinessTitle;

  /// No description provided for @readinessValue.
  ///
  /// In de, this message translates to:
  /// **'≈ {percent} % · Note {grade}'**
  String readinessValue({required Object percent, required Object grade});

  /// No description provided for @readinessHomeDetail.
  ///
  /// In de, this message translates to:
  /// **'Prognose für heute · {coverage} % des Stoffs gelernt'**
  String readinessHomeDetail({required Object coverage});

  /// No description provided for @readinessNoData.
  ///
  /// In de, this message translates to:
  /// **'Beantworte mindestens {n} Fragen für eine Prognose.'**
  String readinessNoData({required Object n});

  /// No description provided for @readinessHeadline.
  ///
  /// In de, this message translates to:
  /// **'So viel würdest du heute voraussichtlich erreichen.'**
  String get readinessHeadline;

  /// No description provided for @readinessGrade.
  ///
  /// In de, this message translates to:
  /// **'Note {grade} · {label}'**
  String readinessGrade({required Object grade, required Object label});

  /// No description provided for @readinessCoverage.
  ///
  /// In de, this message translates to:
  /// **'Stoff gelernt'**
  String get readinessCoverage;

  /// No description provided for @readinessRetention.
  ///
  /// In de, this message translates to:
  /// **'davon sitzt'**
  String get readinessRetention;

  /// No description provided for @readinessBySubject.
  ///
  /// In de, this message translates to:
  /// **'Nach Fach'**
  String get readinessBySubject;

  /// No description provided for @readinessSubjectNoData.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Prognose'**
  String get readinessSubjectNoData;

  /// No description provided for @readinessSubjectDetail.
  ///
  /// In de, this message translates to:
  /// **'{coverage} % gelernt, davon sitzt {retention} %'**
  String readinessSubjectDetail({
    required Object coverage,
    required Object retention,
  });

  /// No description provided for @readinessWeakTopics.
  ///
  /// In de, this message translates to:
  /// **'Schwächste Themen'**
  String get readinessWeakTopics;

  /// No description provided for @readinessTopicDetail.
  ///
  /// In de, this message translates to:
  /// **'{subject} · sitzt zu {percent} %'**
  String readinessTopicDetail({
    required Object subject,
    required Object percent,
  });

  /// No description provided for @readinessNoWeak.
  ///
  /// In de, this message translates to:
  /// **'Unter den begonnenen Themen gibt es gerade keine Schwachstelle.'**
  String get readinessNoWeak;

  /// No description provided for @readinessHowTitle.
  ///
  /// In de, this message translates to:
  /// **'So wird gerechnet'**
  String get readinessHowTitle;

  /// No description provided for @readinessHowBody.
  ///
  /// In de, this message translates to:
  /// **'Die Prognose schätzt aus deinem Lernstand, wie viele Fragen du in einer Woche noch wüsstest. Fragen, die du noch nie beantwortet hast, zählen als nicht gewusst. Die Schätzung ist deshalb vorsichtig und steigt, je mehr Stoff du lernst. Die Fächer gehen mit ihrem Anteil an der Abschlussnote ein. Es ist eine Schätzung, keine Garantie.'**
  String get readinessHowBody;

  /// No description provided for @readinessStartSimulation.
  ///
  /// In de, this message translates to:
  /// **'Prüfungssimulation starten'**
  String get readinessStartSimulation;

  /// No description provided for @bookmarksTitle.
  ///
  /// In de, this message translates to:
  /// **'Merkliste'**
  String get bookmarksTitle;

  /// No description provided for @bookmarkAdd.
  ///
  /// In de, this message translates to:
  /// **'Auf die Merkliste setzen'**
  String get bookmarkAdd;

  /// No description provided for @bookmarkRemove.
  ///
  /// In de, this message translates to:
  /// **'Von der Merkliste nehmen'**
  String get bookmarkRemove;

  /// No description provided for @bookmarksEmptyTitle.
  ///
  /// In de, this message translates to:
  /// **'Noch nichts gemerkt'**
  String get bookmarksEmptyTitle;

  /// No description provided for @bookmarksEmptyBody.
  ///
  /// In de, this message translates to:
  /// **'Setze bei einer Frage das Lesezeichen oder schreibe dir eine Notiz dazu. Beides findest du hier wieder, etwa zum Durchsehen kurz vor der Prüfung.'**
  String get bookmarksEmptyBody;

  /// No description provided for @bookmarksHint.
  ///
  /// In de, this message translates to:
  /// **'Fragen mit Lesezeichen oder eigener Notiz. Tippe eine Frage an, um Lösung und Notiz zu sehen.'**
  String get bookmarksHint;

  /// No description provided for @savedQuestions.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 gemerkte Frage} other{{n} gemerkte Fragen}}'**
  String savedQuestions({required num n});

  /// No description provided for @practiceBookmarks.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Frage mit Lesezeichen üben} other{{n} Fragen mit Lesezeichen üben}}'**
  String practiceBookmarks({required num n});

  /// No description provided for @homeBookmarksDetail.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Lesezeichen und eigene Notizen} =1{1 Frage gemerkt} other{{n} Fragen gemerkt}}'**
  String homeBookmarksDetail({required num n});

  /// No description provided for @weakTrainingTitle.
  ///
  /// In de, this message translates to:
  /// **'Schwächen-Training'**
  String get weakTrainingTitle;

  /// No description provided for @weakTrainingUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Übt deine 3 schwächsten Themen, sobald du einige beantwortet hast'**
  String get weakTrainingUnavailable;

  /// No description provided for @weakTrainingEmptyTitle.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Schwächen erkennbar'**
  String get weakTrainingEmptyTitle;

  /// No description provided for @weakTrainingEmptyBody.
  ///
  /// In de, this message translates to:
  /// **'Das Schwächen-Training sucht die drei Themen heraus, in denen das Gelernte am schlechtesten sitzt. Dafür musst du erst ein paar Themen geübt haben.'**
  String get weakTrainingEmptyBody;

  /// No description provided for @questionMenu.
  ///
  /// In de, this message translates to:
  /// **'Mehr zur Frage'**
  String get questionMenu;

  /// No description provided for @noteTitle.
  ///
  /// In de, this message translates to:
  /// **'Meine Notiz'**
  String get noteTitle;

  /// No description provided for @noteAdd.
  ///
  /// In de, this message translates to:
  /// **'Notiz hinzufügen'**
  String get noteAdd;

  /// No description provided for @noteEdit.
  ///
  /// In de, this message translates to:
  /// **'Notiz bearbeiten'**
  String get noteEdit;

  /// No description provided for @noteDelete.
  ///
  /// In de, this message translates to:
  /// **'Notiz löschen'**
  String get noteDelete;

  /// No description provided for @noteHint.
  ///
  /// In de, this message translates to:
  /// **'Zum Beispiel: nochmal vor der Prüfung anschauen'**
  String get noteHint;

  /// No description provided for @save.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get save;

  /// No description provided for @cheatSheet.
  ///
  /// In de, this message translates to:
  /// **'Spickzettel'**
  String get cheatSheet;

  /// No description provided for @cheatSheetOpen.
  ///
  /// In de, this message translates to:
  /// **'Spickzettel zum Thema'**
  String get cheatSheetOpen;

  /// No description provided for @cheatSheetSummary.
  ///
  /// In de, this message translates to:
  /// **'Merksätze, Formeln und Syntax zum Nachlesen'**
  String get cheatSheetSummary;

  /// No description provided for @reportQuestion.
  ///
  /// In de, this message translates to:
  /// **'Frage melden'**
  String get reportQuestion;

  /// No description provided for @reportLinkCopied.
  ///
  /// In de, this message translates to:
  /// **'GitHub ließ sich nicht öffnen. Der Link zur Meldung ist in der Zwischenablage.'**
  String get reportLinkCopied;

  /// No description provided for @onMistakesList.
  ///
  /// In de, this message translates to:
  /// **'Steht auf der Fehlerliste'**
  String get onMistakesList;

  /// No description provided for @imageZoomHint.
  ///
  /// In de, this message translates to:
  /// **'Antippen zum Vergrößern'**
  String get imageZoomHint;

  /// No description provided for @widgetStreakLabel.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Tag in Folge} other{Tage in Folge}}'**
  String widgetStreakLabel({required num n});

  /// No description provided for @widgetDue.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Für heute alles erledigt} =1{1 Frage fällig} other{{n} Fragen fällig}}'**
  String widgetDue({required num n});

  /// No description provided for @widgetOpenApp.
  ///
  /// In de, this message translates to:
  /// **'App öffnen und loslegen'**
  String get widgetOpenApp;

  /// No description provided for @widgetAddTitle.
  ///
  /// In de, this message translates to:
  /// **'Widget hinzufügen'**
  String get widgetAddTitle;

  /// No description provided for @widgetAddSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Streak und fällige Fragen auf dem Startbildschirm'**
  String get widgetAddSubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
