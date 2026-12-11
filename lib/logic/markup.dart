/// Leichte Auszeichnung in Fragen, Erklärungen und Spickzetteln:
/// Codeblöcke zwischen ``` und `Code` im Fließtext.
library;

/// Ein Stück Text: Fließtext oder Code.
class MarkupPart {
  const MarkupPart(this.text, {required this.code});
  final String text;
  final bool code;

  @override
  bool operator ==(Object other) =>
      other is MarkupPart && other.text == text && other.code == code;

  @override
  int get hashCode => Object.hash(text, code);

  @override
  String toString() => code ? 'Code($text)' : 'Text($text)';
}

const _fence = '```';

/// Zerlegt einen Text in Absätze und Codeblöcke.
///
/// Codeblöcke stehen zwischen Zeilen mit ```; eine Sprachangabe direkt
/// dahinter (```sql) wird überlesen. Fehlt jede solche Markierung und ist
/// [codeAfterBlankLine] gesetzt, gilt die ältere Schreibweise der
/// Fragen-Dateien: Alles nach der ersten Leerzeile ist Code.
List<MarkupPart> parseBlocks(String source, {bool codeAfterBlankLine = false}) {
  if (!source.contains(_fence)) {
    if (codeAfterBlankLine) {
      final split = source.indexOf('\n\n');
      if (split >= 0) {
        return [
          MarkupPart(source.substring(0, split).trim(), code: false),
          MarkupPart(_trimBlankLines(source.substring(split + 2)), code: true),
        ].where((p) => p.text.isNotEmpty).toList();
      }
    }
    final text = source.trim();
    return [if (text.isNotEmpty) MarkupPart(text, code: false)];
  }

  final pieces = source.split(_fence);
  // Ein nicht geschlossener Block bleibt Fließtext, statt den Rest zu
  // verschlucken.
  final closed = pieces.length.isOdd;
  final parts = <MarkupPart>[];
  for (final (i, piece) in pieces.indexed) {
    final isCode = i.isOdd && (closed || i < pieces.length - 1);
    if (isCode) {
      final code = _trimBlankLines(_dropLanguage(piece));
      if (code.isNotEmpty) parts.add(MarkupPart(code, code: true));
    } else {
      final text = (i.isOdd ? '$_fence$piece' : piece).trim();
      if (text.isNotEmpty) parts.add(MarkupPart(text, code: false));
    }
  }
  return parts;
}

/// Zerlegt eine Zeile in Fließtext und `Code` zwischen Backticks. Ein
/// einzelner Backtick ohne Partner bleibt ein gewöhnliches Zeichen.
List<MarkupPart> parseInline(String source) {
  final pieces = source.split('`');
  if (pieces.length < 3) return [MarkupPart(source, code: false)];
  final closed = pieces.length.isOdd;
  final parts = <MarkupPart>[];
  for (final (i, piece) in pieces.indexed) {
    final isCode = i.isOdd && (closed || i < pieces.length - 1);
    final text = !isCode && i.isOdd ? '`$piece' : piece;
    if (text.isEmpty) continue;
    if (!isCode && parts.isNotEmpty && !parts.last.code) {
      parts[parts.length - 1] = MarkupPart(
        '${parts.last.text}$text',
        code: false,
      );
    } else {
      parts.add(MarkupPart(text, code: isCode));
    }
  }
  return parts;
}

/// Der Text ohne Auszeichnung, etwa für Listen, die nur die erste Zeile
/// einer Frage zeigen.
String plainFirstLine(String source) =>
    source.split('\n').first.replaceAll('`', '').trim();

String _dropLanguage(String block) {
  final end = block.indexOf('\n');
  if (end <= 0) return block;
  return RegExp(r'^[A-Za-z0-9+#]+$').hasMatch(block.substring(0, end))
      ? block.substring(end + 1)
      : block;
}

/// Entfernt leere Zeilen am Anfang und Ende, lässt Einrückung aber stehen.
String _trimBlankLines(String code) {
  final lines = code.split('\n');
  while (lines.isNotEmpty && lines.first.trim().isEmpty) {
    lines.removeAt(0);
  }
  while (lines.isNotEmpty && lines.last.trim().isEmpty) {
    lines.removeLast();
  }
  return lines.join('\n');
}
