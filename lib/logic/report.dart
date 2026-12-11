/// „Frage melden“: ein vorausgefülltes GitHub-Issue zu einer Frage.
library;

import '../models/content.dart';
import 'markup.dart';

/// Projekt, in dem Fehler in Fragen gemeldet werden.
const String issueRepository = 'Ben-Scr/FIAE-Trainer';

/// Längster Titel eines gemeldeten Issues.
const int _maxTitleLength = 90;

/// Adresse, die auf GitHub ein neues Issue mit Fragen-ID, Thema und Fragetext
/// öffnet. Abschicken muss es der Nutzer selbst, die App sendet nichts.
///
/// Titel und Text sind bewusst auf Deutsch, in der Sprache der Fragen.
Uri reportIssueUri(Content content, Question question) {
  final subject = content.subject(question.subjectId);
  final category = content.category(question.categoryKey)!;
  final topic = content.topicOf(question);

  var summary = plainFirstLine(question.text);
  if (summary.length > _maxTitleLength) {
    summary = '${summary.substring(0, _maxTitleLength - 1).trimRight()}…';
  }

  final quoted = question.text.split('\n').map((line) => '> $line').join('\n');
  final body =
      '''
**Fragen-ID:** `${question.id}`
**Thema:** ${subject.short} › ${category.title} › ${topic.title}

$quoted

**Was stimmt nicht?**
<!-- Zum Beispiel: falsche Lösung, Tippfehler, unklare Frage, veraltete Rechtslage. -->

''';

  return Uri.https('github.com', '/$issueRepository/issues/new', {
    'title': 'Frage ${question.id}: $summary',
    'body': body,
  });
}
