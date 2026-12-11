# FIAE Trainer

Lern-App zur Vorbereitung auf die Abschlussprüfung Fachinformatiker Anwendungsentwicklung. Gebaut mit Flutter, läuft auf Android und im Browser. Alle Daten bleiben lokal auf dem Gerät.

<p>
  <img src="docs/screenshots/home.png" alt="Startseite mit Tagesziel und Fächern" width="240">
  <img src="docs/screenshots/topics.png" alt="Themenübersicht mit Suche" width="240">
  <img src="docs/screenshots/exam.png" alt="Einrichtung einer Testprüfung" width="240">
</p>

## Funktionen

- **Lernen mit Spaced Repetition:** Jede Frage wird nach FSRS 4.5 wieder vorgelegt, kurz bevor man sie vergisst.
- **Vier Fächer:** AP1, Planung, Algorithmen und WiSo, gegliedert in Kategorien und Themen, mit Suche.
- **Fünf Fragearten:** Einfach- und Mehrfachauswahl, Zahleneingabe, Reihenfolge und Zuordnung.
- **Erklärungen:** Jede Frage erklärt die richtige Antwort, teils mit Hinweisen zu den falschen Antworten und einer Quelle.
- **Offene Aufgaben:** Pseudocode, SQL und Erklärungen wie in der schriftlichen Prüfung. Erst selbst lösen, dann mit der Musterlösung vergleichen und sich selbst einschätzen.
- **Testprüfung:** 5, 10 oder 20 Fragen auf Zeit, ohne Auflösung während der Prüfung, Note nach dem IHK-Schlüssel.
- **Prüfungssimulation:** Ein Fach in der echten Prüfungszeit mit 100 Punkten aus offenen Aufgaben und Fragen. Die offenen Aufgaben bewertet man nach der Abgabe selbst.
- **Prüfungsreife:** Schätzt aus dem Lernstand das voraussichtliche Ergebnis je Fach und nennt die schwächsten Themen.
- **Fehlerliste:** Falsch beantwortete Fragen gezielt wiederholen.
- **Statistik und Streak:** Lernzeit, Trefferquote und Lerntage. Ein Tag zählt ab 10 beantworteten Fragen.
- **Töne:** Kurze Rückmeldung beim Auswählen, bei richtigen und falschen Antworten und am Ende einer Runde, abschaltbar.
- **Einstellungen:** Prüfungstermin mit Countdown, neue Fragen pro Tag, tägliche Lern-Erinnerung, Töne, helles und dunkles Design, Sprache Deutsch oder Englisch (Oberfläche; die Fragen sind deutsch).

<img src="docs/diagramm-letzte-7-tage.png" alt="Diagramm der Lernzeit in den letzten 7 Tagen" width="320">

## Im Browser nutzen

Die Web-App läuft ohne Installation unter **https://ben-scr.github.io/FIAE-Trainer/**. Der Lernstand wird nur im jeweiligen Browser gespeichert.

## Selbst bauen und starten

Voraussetzung ist ein installiertes [Flutter SDK](https://docs.flutter.dev/get-started/install).

```bash
flutter pub get
```

```bash
flutter run
```

Im Browser:

```bash
flutter run -d chrome
```

Tests:

```bash
flutter test
```

## Aufbau

| Ordner | Inhalt |
|---|---|
| `lib/screens/` | Bildschirme: Start, Themen, Lernen, Testprüfung, Fehlerliste, Statistik, Einstellungen |
| `lib/logic/` | FSRS, Zusammenstellung von Lernsitzungen und Prüfungen, Statistik |
| `lib/models/` | Lerninhalte und Nutzerdaten |
| `lib/state/`, `lib/data/` | Zustand (Riverpod), Speicherung (`shared_preferences`), Laden der Fragen |
| `lib/services/` | Lern-Erinnerungen |
| `assets/questions/` | Fragen als JSON, eine Datei je Fach |

## Fragen ergänzen

Die Fragen stehen in `assets/questions/<fach>.json`, gegliedert nach Fach → Kategorie → Thema → Frage:

```json
{
  "id": "ws-bbig-001",
  "type": "single",
  "question": "Wie lang darf die Probezeit in einem Berufsausbildungsverhältnis sein?",
  "options": ["Höchstens 2 Wochen", "Mindestens 1 und höchstens 4 Monate", "Genau 6 Monate"],
  "correct": [1],
  "explanation": "Die Probezeit dauert mindestens einen und höchstens vier Monate.",
  "hints": { "2": "Sechs Monate gelten im normalen Arbeitsverhältnis." },
  "source": "§ 20 BBiG"
}
```

- `explanation` ist bei jeder Frage Pflicht, `source` ist optional.
- `type` legt die Frageart und die weiteren Felder fest:

| `type` | Felder |
|---|---|
| `single`, `multiple` | `options` und `correct` mit den Positionen der richtigen Antworten, gezählt ab 0. `single` hat genau eine Lösung. Optional `hints` mit Hinweisen zu falschen Antworten. |
| `number` | `answer` als Zahl, optional `tolerance` (erlaubte Abweichung) und `unit` (Einheit hinter dem Eingabefeld). |
| `order` | `items`: mindestens drei Einträge in der richtigen Reihenfolge. Die App mischt sie. |
| `match` | `pairs`: mindestens zwei Paare `["links", "rechts"]`, die zusammengehören. |
| `open` | Offene Aufgabe. `solution`: Musterlösung, Code zwischen zwei Zeilen mit drei Backticks. Optional `keyPoints` (worauf es ankommt) und `points` (gerade Zahl, Standard 6). `explanation` ist hier freiwillig. |

## Lizenzen

Quellen und Lizenzen der Schriften und Bilder stehen in [ASSETS.md](ASSETS.md).

## Branches & CI

- `dev` – laufende Entwicklung. Jeder Push wird geprüft (Format, Analyse, Tests) und baut Android- und Web-Artefakte.
- `main` – stabiler Release-Branch. Zusätzlich ein GitHub-Release `v<Version>` mit APK, AAB und Web-Paket, und die Web-App wird auf GitHub Pages veröffentlicht.

Neues Release: `version` in `pubspec.yaml` auf `dev` erhöhen, dann `dev` nach `main` mergen.

Die Artefakte eines Laufs liegen unter *Actions → Lauf → Artifacts*. Workflow: [.github/workflows/ci.yml](.github/workflows/ci.yml).

Für eine feste Android-Signatur die Repository-Secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` und `ANDROID_KEY_PASSWORD` setzen; ohne sie wird mit dem Debug-Schlüssel signiert.
