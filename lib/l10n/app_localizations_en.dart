// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get done => 'Done';

  @override
  String get next => 'Next';

  @override
  String get undo => 'Undo';

  @override
  String get delete => 'Delete';

  @override
  String percent({required Object value}) {
    return '$value%';
  }

  @override
  String clockTime({required Object time}) {
    return '$time';
  }

  @override
  String daysCount({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String progressSecure({required Object n}) {
    return '$n secure';
  }

  @override
  String progressLearning({required Object n}) {
    return '$n in progress';
  }

  @override
  String progressFresh({required Object n}) {
    return '$n new';
  }

  @override
  String progressSummary({
    required Object secure,
    required Object learning,
    required Object fresh,
  }) {
    return '$secure secure · $learning in progress · $fresh new';
  }

  @override
  String progressSummarySemantic({
    required Object secure,
    required Object learning,
    required Object fresh,
  }) {
    return '$secure secure, $learning in progress, $fresh new';
  }

  @override
  String get masteryFresh => 'new';

  @override
  String get masteryLearning => 'in progress';

  @override
  String get masterySecure => 'secure';

  @override
  String get tabHome => 'Home';

  @override
  String get tabTopics => 'Topics';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabSettings => 'Settings';

  @override
  String get searchHint => 'Search topics or questions';

  @override
  String get searchClear => 'Clear search';

  @override
  String get today => 'Today';

  @override
  String get subjects => 'Subjects';

  @override
  String percentOverall({required Object value}) {
    return '$value% overall';
  }

  @override
  String get practice => 'Practice';

  @override
  String get mistakesTitle => 'Mistakes list';

  @override
  String homeMistakesDetail({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n questions recently answered incorrectly',
      one: '1 question recently answered incorrectly',
      zero: 'No open mistakes',
    );
    return '$_temp0';
  }

  @override
  String get mockExam => 'Mock exam';

  @override
  String get homeExamDetail => 'Answers and grade only after you submit';

  @override
  String get examHistory => 'Exam history';

  @override
  String homeHistoryDetail({required num n, required Object percent}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n mock exams, latest $percent%',
      one: '1 mock exam, latest $percent%',
      zero: 'No mock exam submitted yet',
    );
    return '$_temp0';
  }

  @override
  String streakChipSemantic({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return 'Streak: $_temp0. Show details';
  }

  @override
  String get streakStatusReached => 'Today already counts. Continue tomorrow.';

  @override
  String streakStatusAtRisk({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more questions',
      one: '1 more question',
    );
    return 'Answer $_temp0 or your streak ends today.';
  }

  @override
  String streakStatusStart({required Object n}) {
    return 'Answer $n questions today to start a streak.';
  }

  @override
  String get streakInARow => 'studied in a row';

  @override
  String get answeredToday => 'Answered today';

  @override
  String ofGoalQuestions({required Object n, required Object goal}) {
    return '$n of $goal questions';
  }

  @override
  String get longestStreakLabel => 'Longest streak';

  @override
  String streakRule({required Object n}) {
    return 'A day counts once you have answered at least $n questions.';
  }

  @override
  String get dayGoalReached => 'goal reached';

  @override
  String get dayStarted => 'started';

  @override
  String get dayNotStudied => 'not studied';

  @override
  String get dailyGoalReached => 'Daily goal reached';

  @override
  String get streakStartsToday =>
      'Your streak starts today. Continue tomorrow.';

  @override
  String streakStandsAt({required Object n}) {
    return 'Your streak is at $n days.';
  }

  @override
  String questionsLeft({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n questions',
      one: '1 question',
    );
    return '$_temp0 to go';
  }

  @override
  String get thenDayCounts => 'Then the day counts toward your streak.';

  @override
  String studyQuestions({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Study $n questions',
      one: 'Study 1 question',
    );
    return '$_temp0';
  }

  @override
  String get allReviewedPracticeTopic => 'Done for today. Practice a topic';

  @override
  String subjectPercentSemantic({
    required Object name,
    required Object percent,
  }) {
    return '$name, $percent percent';
  }

  @override
  String get examPast => 'Your exam date is in the past.';

  @override
  String get examToday => 'Your exam is today. Good luck!';

  @override
  String get examTomorrow => 'Your exam is tomorrow.';

  @override
  String examInDays({required Object days}) {
    return '$days days until the exam';
  }

  @override
  String get dailyGoalDone => 'Daily goal reached!';

  @override
  String streakLabel({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return 'Streak: $_temp0';
  }

  @override
  String daysInARow({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days in a row',
      one: 'day in a row',
    );
    return '$_temp0';
  }

  @override
  String get streakMilestone3 => 'Three days in a row. The flame is growing.';

  @override
  String get streakMilestone7 => 'A whole week in a row!';

  @override
  String get streakMilestone14 => 'Two weeks in a row!';

  @override
  String get streakMilestone30 => 'A whole month in a row!';

  @override
  String streakMilestoneDays({required Object n}) {
    return '$n days in a row!';
  }

  @override
  String get streakMilestone365 => 'A whole year in a row!';

  @override
  String get streakRecord => 'New record: your longest streak so far!';

  @override
  String get backupCopied => 'Backup copied. Paste it into a note or an email.';

  @override
  String get clipboardEmpty => 'The clipboard contains no text.';

  @override
  String get backupRestoreTitle => 'Restore backup?';

  @override
  String backupRestoreBody({
    required Object cards,
    required Object exams,
    required Object days,
  }) {
    return 'The backup contains $cards studied questions, $exams mock exams and $days study days.\n\nYour current data on this device will be replaced. This cannot be undone.';
  }

  @override
  String backupRestoreBodyDated({
    required Object date,
    required Object cards,
    required Object exams,
    required Object days,
  }) {
    return 'The backup from $date contains $cards studied questions, $exams mock exams and $days study days.\n\nYour current data on this device will be replaced. This cannot be undone.';
  }

  @override
  String get replace => 'Replace';

  @override
  String get backupRestored => 'Backup restored';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupIntro =>
      'Your progress is stored only on this device. A backup lets you take it to another device or to the browser.';

  @override
  String get exportTitle => 'Export';

  @override
  String get importTitle => 'Import';

  @override
  String backupSummary({
    required Object cards,
    required Object exams,
    required Object days,
  }) {
    return '$cards studied questions · $exams mock exams · $days study days';
  }

  @override
  String get backupExportHint =>
      'The backup is plain text. It is copied to the clipboard; paste it into a note, a file or an email to yourself.';

  @override
  String get backupCopy => 'Copy backup';

  @override
  String get backupPasteHint => 'Paste the backup text here';

  @override
  String get paste => 'Paste';

  @override
  String get backupRestore => 'Restore backup';

  @override
  String get backupErrorEmpty => 'The field is empty.';

  @override
  String get backupErrorIncomplete =>
      'The text is not a complete backup. Was it copied in full?';

  @override
  String get backupErrorForeign => 'The text is not a FIAE Trainer backup.';

  @override
  String get backupErrorNewer =>
      'The backup comes from a newer version of the app.';

  @override
  String get backupErrorNoData => 'The backup contains no data.';

  @override
  String get backupErrorCorrupt => 'The backup data is corrupted.';

  @override
  String get noOpenMistakes => 'No open mistakes';

  @override
  String get mistakesEmptyBody =>
      'Questions you answer incorrectly end up here until you have answered them correctly twice. You can also add questions from a question\'s menu in the topic overview.';

  @override
  String openQuestions({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n open questions',
      one: '1 open question',
    );
    return '$_temp0';
  }

  @override
  String get mistakesHint =>
      'A question disappears once you have answered it correctly twice. Tap a question to remove it manually.';

  @override
  String get mistakeRemoved => 'Removed from the mistakes list';

  @override
  String get mistakeAdded => 'Added to the mistakes list';

  @override
  String get removeFromMistakes => 'Remove from the mistakes list';

  @override
  String get addToMistakes => 'Add to the mistakes list';

  @override
  String reviewMistakes({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Review $n mistakes',
      one: 'Review 1 mistake',
    );
    return '$_temp0';
  }

  @override
  String answerSemantic({required Object letter}) {
    return 'Answer $letter';
  }

  @override
  String get instructionMultiple => 'Several answers are correct';

  @override
  String get instructionNumber => 'Enter the result as a number';

  @override
  String get instructionOrder => 'Drag the items into the correct order';

  @override
  String get instructionMatch => 'Assign the matching item to each entry';

  @override
  String get feedbackCorrect => 'Correct';

  @override
  String get feedbackUnanswered => 'Not answered';

  @override
  String get feedbackWrong => 'Incorrect';

  @override
  String yourAnswerQuoted({required Object answer}) {
    return 'Your answer “$answer”';
  }

  @override
  String get correctIs => 'Correct answer';

  @override
  String get whyIsThat => 'WHY IS THAT?';

  @override
  String get numberHint => 'Number';

  @override
  String matchSemantic({required Object item}) {
    return 'Match for $item';
  }

  @override
  String get select => 'Select';

  @override
  String correctValue({required Object value}) {
    return 'Correct: $value';
  }

  @override
  String get whatMatches => 'What matches';

  @override
  String get alreadyAssigned => 'already assigned';

  @override
  String get nothingAssigned => 'nothing assigned';

  @override
  String get examDate => 'Exam date';

  @override
  String get notificationsBlockedLater =>
      'Notifications are blocked. You can allow them later in the system settings.';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get welcome => 'Welcome';

  @override
  String get welcomeIntro =>
      'FIAE Trainer quizzes you for a few minutes every day and repeats what hasn\'t stuck yet. Two details help with that. Both are optional.';

  @override
  String get setDate => 'Set a date';

  @override
  String get welcomeExamSubtitle => 'Reviews are scheduled up to that date';

  @override
  String get reminder => 'Reminder';

  @override
  String get remindDaily => 'Daily reminder';

  @override
  String get welcomeReminderSubtitle => 'Only while the daily goal is open';

  @override
  String get notAvailableOnDevice => 'Not available on this device';

  @override
  String get time => 'Time';

  @override
  String get getStarted => 'Get started';

  @override
  String get skip => 'Skip';

  @override
  String get notificationsBlockedSettings =>
      'Notifications are blocked for FIAE Trainer. Allow them in the system settings.';

  @override
  String get resetTitle => 'Reset progress?';

  @override
  String get resetBody =>
      'Learning progress, streak, statistics and exam results will be deleted. This cannot be undone.';

  @override
  String get reset => 'Reset';

  @override
  String get resetDone => 'Progress reset';

  @override
  String get groupLearning => 'Learning';

  @override
  String get notSet => 'Not set';

  @override
  String get removeExamDate => 'Remove exam date';

  @override
  String get newPerDay => 'New questions per day';

  @override
  String get newPerDaySubtitle => 'In “Due today” mode';

  @override
  String get studyReminder => 'Study reminder';

  @override
  String get reminderSubtitle => 'Daily, while the daily goal is open';

  @override
  String get sounds => 'Sounds';

  @override
  String get soundsSubtitle => 'When answering and at the end of a round';

  @override
  String get appearance => 'Appearance';

  @override
  String get data => 'Data';

  @override
  String get backupSubtitle => 'Export or import progress';

  @override
  String get resetProgress => 'Reset progress';

  @override
  String get resetSubtitle =>
      'Deletes learning progress, statistics and exam results';

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String themeSemantic({required Object label}) {
    return 'Theme $label';
  }

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String categoryIn({required Object subject}) {
    return 'Category in $subject';
  }

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get nothingFoundHint =>
      'Try a different term, for example “SQL” or “Kündigung”.';

  @override
  String get questions => 'Questions';

  @override
  String shareOfFinalGrade({required Object weight}) {
    return '$weight% of the final grade';
  }

  @override
  String examMinutes({required Object minutes}) {
    return '$minutes-minute exam';
  }

  @override
  String get learningProgress => 'Learning progress';

  @override
  String get practiceSubject => 'Practice subject';

  @override
  String get categories => 'Categories';

  @override
  String questionsAndPercent({required Object n, required Object percent}) {
    return '$n questions · $percent%';
  }

  @override
  String practiceItemSemantic({required Object name}) {
    return 'Practice $name';
  }

  @override
  String questionsAndSecure({required Object n, required Object secure}) {
    return '$n questions · $secure secure';
  }

  @override
  String get startQuiz => 'Start quiz';

  @override
  String get typeSingle => 'Single choice';

  @override
  String get typeMultiple => 'Multiple choice';

  @override
  String get typeNumber => 'Number';

  @override
  String get typeOrder => 'Ordering';

  @override
  String get typeMatch => 'Matching';

  @override
  String get notesCollapse => 'Collapse cheat sheet';

  @override
  String get notesExpand => 'Open cheat sheet';

  @override
  String get studyNotes => 'Cheat sheet';

  @override
  String notesCount({required Object n}) {
    return '$n key points to read up on';
  }

  @override
  String get dueToday => 'Due today';

  @override
  String get endSession => 'End session';

  @override
  String get endSessionTitle => 'End session?';

  @override
  String get endSessionBody =>
      'Questions you already answered stay saved. The remaining questions of this round are dropped.';

  @override
  String get endSessionConfirm => 'End';

  @override
  String get keepStudying => 'Keep studying';

  @override
  String get previousQuestion => 'Previous question';

  @override
  String get repetition => 'Review';

  @override
  String get summary => 'Summary';

  @override
  String get check => 'Check';

  @override
  String get comesBackSooner => 'Coming back sooner';

  @override
  String get wasUnsure => 'Was unsure';

  @override
  String get mistakesCleared => 'Mistakes list cleared';

  @override
  String get allReviewedToday => 'Everything is reviewed for today';

  @override
  String get noMistakesLeft => 'No mistakes are left.';

  @override
  String get newQuestionsTomorrow =>
      'New questions arrive tomorrow. You can practice a specific topic at any time.';

  @override
  String get toTopics => 'Go to topics';

  @override
  String studiedTodayOf({required Object n, required Object goal}) {
    return 'Answered today: $n of $goal questions';
  }

  @override
  String get correctLower => 'correct';

  @override
  String get allCorrect => 'All correct';

  @override
  String get wellDone => 'Well done';

  @override
  String get keepGoing => 'Keep at it, it pays off';

  @override
  String sessionSummary({required Object title, required Object duration}) {
    return '$title · studied $duration';
  }

  @override
  String questionsToGoal({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n questions',
      one: '1 question',
    );
    return '$_temp0 to the daily goal';
  }

  @override
  String get forReview => 'For review';

  @override
  String get anotherRound => 'Another round';

  @override
  String get yourAnswer => 'Your answer';

  @override
  String get correctSolution => 'Correct solution';

  @override
  String get correctlyChosen => 'Correctly chosen';

  @override
  String get correctAnswer => 'Correct answer';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get totalStudyTime => 'Total study time';

  @override
  String get currentStreakLabel => 'Current streak';

  @override
  String get answers => 'Answers';

  @override
  String get accuracy => 'Accuracy';

  @override
  String studyDays({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Study days',
      one: 'Study day',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get timeByCategory => 'Study time by category';

  @override
  String get inLast7Days => 'in the last 7 days';

  @override
  String reachedOf7({required Object n}) {
    return '$n of 7 days';
  }

  @override
  String get dailyGoalOpen => 'Daily goal open';

  @override
  String get numbersMinutesPerDay => 'Numbers: minutes per day';

  @override
  String get notStudiedYet => 'not studied yet';

  @override
  String percentCorrect({required Object value}) {
    return '$value% correct';
  }

  @override
  String get allSubjects => 'All subjects';

  @override
  String get subject => 'Subject';

  @override
  String get examLength => 'Length';

  @override
  String nQuestions({required Object n}) {
    return '$n questions';
  }

  @override
  String examRuleQuestions({required Object count}) {
    return '$count questions from all categories';
  }

  @override
  String examRuleQuestionsLimited({required Object count}) {
    return '$count questions from all categories (this subject has no more yet)';
  }

  @override
  String examRuleTime({required Object count}) {
    return '$count minutes';
  }

  @override
  String get examRuleNoFeedback => 'No answers revealed during the exam';

  @override
  String get examRuleGrade => 'Graded on the IHK scale, pass from 50%';

  @override
  String get startExam => 'Start exam';

  @override
  String get latestResults => 'Latest results';

  @override
  String get viewHistory => 'View history';

  @override
  String correctOf({required Object correct, required Object total}) {
    return '$correct of $total correct';
  }

  @override
  String get submitExamTitle => 'Submit exam?';

  @override
  String get submitAllAnswered =>
      'You have answered all questions. After submitting you can\'t change anything.';

  @override
  String submitOpen({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n questions are still open and count as wrong.',
      one: 'One question is still open and counts as wrong.',
    );
    return '$_temp0';
  }

  @override
  String get continueEditing => 'Keep working';

  @override
  String get submit => 'Submit';

  @override
  String get cancelExamTitle => 'Cancel exam?';

  @override
  String get cancelExamBody =>
      'Your answers will be discarded and there will be no result.';

  @override
  String get cancelExam => 'Cancel exam';

  @override
  String get cancelExamTooltip => 'Cancel exam';

  @override
  String get overview => 'Overview';

  @override
  String examOverviewStatus({
    required Object answered,
    required Object total,
    required Object flagged,
  }) {
    return '$answered of $total answered · $flagged flagged';
  }

  @override
  String get noQuestionsForSelection =>
      'There are no questions for this selection yet.';

  @override
  String questionOf({required Object n, required Object total}) {
    return 'Question $n of $total';
  }

  @override
  String get overviewTooltip => 'Overview of all questions';

  @override
  String get unflag => 'Remove flag';

  @override
  String get flagQuestion => 'Flag question';

  @override
  String get flagged => 'Flagged';

  @override
  String get flag => 'Flag';

  @override
  String questionNumber({required Object n}) {
    return 'Question $n';
  }

  @override
  String get answeredLower => 'answered';

  @override
  String get openLower => 'open';

  @override
  String get flaggedLower => 'flagged';

  @override
  String get result => 'Result';

  @override
  String get resultGone => 'This result no longer exists.';

  @override
  String get grade => 'Grade';

  @override
  String get passed => 'Passed';

  @override
  String get notPassed => 'Failed';

  @override
  String examResultDetail({
    required Object correct,
    required Object total,
    required Object time,
    required Object limit,
  }) {
    return '$correct of $total correct · $time of $limit minutes';
  }

  @override
  String get byCategory => 'By category';

  @override
  String get allQuestions => 'All questions';

  @override
  String get onlyWrong => 'Wrong only';

  @override
  String get noWrongAnswers => 'No wrong answers. Great job!';

  @override
  String get gradeVeryGood => 'very good';

  @override
  String get gradeGood => 'good';

  @override
  String get gradeSatisfactory => 'satisfactory';

  @override
  String get gradeSufficient => 'sufficient';

  @override
  String get gradePoor => 'poor';

  @override
  String get gradeInsufficient => 'insufficient';

  @override
  String get noExamYet => 'No mock exam yet';

  @override
  String get noExamYetBody =>
      'After your first mock exam you\'ll see here how your results develop.';

  @override
  String get startMockExam => 'Start mock exam';

  @override
  String get exams => 'Exams';

  @override
  String get average => 'Average';

  @override
  String get best => 'Best';

  @override
  String get passedLower => 'passed';

  @override
  String get history => 'History';

  @override
  String historyAllExams({required Object n}) {
    return 'All $n exams, oldest on the left. 50% or more is a pass.';
  }

  @override
  String historyRecentExams({required Object n}) {
    return 'The last $n exams, oldest on the left. 50% or more is a pass.';
  }

  @override
  String get allResults => 'All results';

  @override
  String get swipeToDelete => 'Swipe a result to the left to delete it.';

  @override
  String get deleteResultTitle => 'Delete result?';

  @override
  String deleteResultBody({required Object title, required Object percent}) {
    return '$title, $percent%. Your learning progress is kept.';
  }

  @override
  String reminderStreakTitle({required Object streak}) {
    return 'Your $streak-day streak is waiting';
  }

  @override
  String get reminderDefaultTitle => 'Time for a round of FIAE';

  @override
  String reminderStreakBody({required Object n}) {
    return 'Answer $n questions and the streak continues.';
  }

  @override
  String get reminderDefaultBody => 'A short round is enough to keep going.';

  @override
  String get reminderChannelDescription =>
      'Daily reminder for your study round';

  @override
  String get instructionOpen =>
      'Open task: solve it yourself first, then compare with the model solution';

  @override
  String get openAnswerHint =>
      'Your answer (optional). You can also write on paper.';

  @override
  String get selfNone => 'Didn\'t know';

  @override
  String get selfPartly => 'Partly';

  @override
  String get selfSolved => 'Knew it';

  @override
  String get selfEasy => 'Easy';

  @override
  String selfRatedAs({required Object rating}) {
    return 'Your rating: $rating';
  }

  @override
  String get modelSolution => 'MODEL SOLUTION';

  @override
  String get keyPoints => 'KEY POINTS';

  @override
  String get remark => 'NOTE';

  @override
  String get nothingNoted => 'Nothing noted in the app';

  @override
  String get selfRatingPrompt => 'How good was your answer?';

  @override
  String get showSolution => 'Show solution';

  @override
  String get typeOpen => 'Open task';

  @override
  String get examKind => 'Type';

  @override
  String get quickTest => 'Quick test';

  @override
  String get examSimulation => 'Exam simulation';

  @override
  String simulationOf({required Object subject}) {
    return '$subject simulation';
  }

  @override
  String simRuleTasks({required Object points}) {
    return 'Open tasks and questions, $points points in total';
  }

  @override
  String simRuleClosedOnly({required Object points}) {
    return 'Questions from all categories, $points points in total';
  }

  @override
  String simRuleTime({required Object minutes}) {
    return '$minutes minutes, as in the real exam';
  }

  @override
  String get simRuleSelf =>
      'After submitting, you grade the open tasks yourself against the model solution';

  @override
  String pointsOf({required Object points, required Object max}) {
    return '$points of $max points';
  }

  @override
  String pointsShort({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String taskNumber({required Object n}) {
    return 'Task $n';
  }

  @override
  String get gradingTitle => 'Grade open tasks';

  @override
  String get gradingIntro =>
      'Compare your answers with the model solution and rate yourself honestly. “Partly” earns half the points.';

  @override
  String gradingProgress({required Object rated, required Object total}) {
    return '$rated of $total graded';
  }

  @override
  String get showResult => 'Show result';

  @override
  String examResultPoints({
    required Object points,
    required Object max,
    required Object time,
    required Object limit,
  }) {
    return '$points of $max points · $time of $limit minutes';
  }

  @override
  String get readinessTitle => 'Exam readiness';

  @override
  String readinessValue({required Object percent, required Object grade}) {
    return '≈ $percent% · grade $grade';
  }

  @override
  String readinessHomeDetail({required Object coverage}) {
    return 'Estimate for today · $coverage% of the material studied';
  }

  @override
  String readinessNoData({required Object n}) {
    return 'Answer at least $n questions to get an estimate.';
  }

  @override
  String get readinessHeadline =>
      'This is what you would probably score today.';

  @override
  String readinessGrade({required Object grade, required Object label}) {
    return 'Grade $grade · $label';
  }

  @override
  String get readinessCoverage => 'Material studied';

  @override
  String get readinessRetention => 'of which sticks';

  @override
  String get readinessBySubject => 'By subject';

  @override
  String get readinessSubjectNoData => 'No estimate yet';

  @override
  String readinessSubjectDetail({
    required Object coverage,
    required Object retention,
  }) {
    return '$coverage% studied, of which $retention% sticks';
  }

  @override
  String get readinessWeakTopics => 'Weakest topics';

  @override
  String readinessTopicDetail({
    required Object subject,
    required Object percent,
  }) {
    return '$subject · $percent% sticks';
  }

  @override
  String get readinessNoWeak =>
      'There is currently no weak spot among the topics you have started.';

  @override
  String get readinessHowTitle => 'How it is calculated';

  @override
  String get readinessHowBody =>
      'The estimate uses your learning progress to gauge how many questions you would still know a week from now. Questions you have never answered count as not known. The estimate is therefore cautious and rises as you cover more material. Subjects are weighted by their share of the final grade. It is an estimate, not a guarantee.';

  @override
  String get readinessStartSimulation => 'Start exam simulation';

  @override
  String get bookmarksTitle => 'Saved questions';

  @override
  String get bookmarkAdd => 'Save this question';

  @override
  String get bookmarkRemove => 'Remove from saved questions';

  @override
  String get bookmarksEmptyTitle => 'Nothing saved yet';

  @override
  String get bookmarksEmptyBody =>
      'Bookmark a question or write yourself a note about it. You will find both here, for example to go through shortly before the exam.';

  @override
  String get bookmarksHint =>
      'Questions with a bookmark or a note of your own. Tap a question to see the solution and your note.';

  @override
  String savedQuestions({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n saved questions',
      one: '1 saved question',
    );
    return '$_temp0';
  }

  @override
  String practiceBookmarks({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Practise $n bookmarked questions',
      one: 'Practise 1 bookmarked question',
    );
    return '$_temp0';
  }

  @override
  String homeBookmarksDetail({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n questions saved',
      one: '1 question saved',
      zero: 'Bookmarks and your own notes',
    );
    return '$_temp0';
  }

  @override
  String get weakTrainingTitle => 'Weak spot training';

  @override
  String get weakTrainingUnavailable =>
      'Practises your 3 weakest topics once you have answered a few';

  @override
  String get weakTrainingEmptyTitle => 'No weak spots to see yet';

  @override
  String get weakTrainingEmptyBody =>
      'Weak spot training picks the three topics where what you have learned sticks least. For that you need to have practised a few topics first.';

  @override
  String get questionMenu => 'More about this question';

  @override
  String get noteTitle => 'My note';

  @override
  String get noteAdd => 'Add a note';

  @override
  String get noteEdit => 'Edit note';

  @override
  String get noteDelete => 'Delete note';

  @override
  String get noteHint => 'For example: look at this again before the exam';

  @override
  String get save => 'Save';

  @override
  String get cheatSheet => 'Cheat sheet';

  @override
  String get cheatSheetOpen => 'Cheat sheet for this topic';

  @override
  String get cheatSheetSummary => 'Key points, formulas and syntax to look up';

  @override
  String get reportQuestion => 'Report this question';

  @override
  String get reportLinkCopied =>
      'GitHub could not be opened. The link for your report is on the clipboard.';

  @override
  String get onMistakesList => 'On the mistakes list';

  @override
  String get imageZoomHint => 'Tap to enlarge';

  @override
  String widgetStreakLabel({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days in a row',
      one: 'day in a row',
    );
    return '$_temp0';
  }

  @override
  String widgetDue({required num n}) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n questions due',
      one: '1 question due',
      zero: 'All done for today',
    );
    return '$_temp0';
  }

  @override
  String get widgetOpenApp => 'Open the app to get started';

  @override
  String get widgetAddTitle => 'Add widget';

  @override
  String get widgetAddSubtitle =>
      'Streak and due questions on your home screen';
}
