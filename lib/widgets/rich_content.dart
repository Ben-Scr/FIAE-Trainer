import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../logic/markup.dart';
import '../models/content.dart';
import '../theme/app_theme.dart';

/// Schrift mit fester Zeichenbreite für Code, SQL und Tabellen. Sie liegt
/// der App bei: Auf eine Systemschrift ist kein Verlass, im Browser fiele
/// der Text sonst auf eine Schrift mit wechselnder Zeichenbreite zurück.
const codeTextStyle = TextStyle(
  fontFamily: 'RobotoMono',
  fontFamilyFallback: ['monospace', 'Menlo', 'Courier New'],
  fontSize: 14,
  height: 1.5,
  fontWeight: FontWeight.w400,
  letterSpacing: 0,
);

/// Eine Zeile oder ein Absatz mit `Code` im Fließtext. Enthält der Text
/// selbst Zeilenumbrüche (etwa eine CSV-Zeile als Antwort), wird er ganz in
/// fester Zeichenbreite gesetzt, damit Spalten untereinander stehen.
class ContentText extends StatelessWidget {
  const ContentText(this.text, {super.key, this.style});
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = style ?? theme.textTheme.bodyLarge!;
    if (text.contains('\n')) {
      return Text(
        text,
        style: base.merge(codeTextStyle).copyWith(fontSize: base.fontSize),
      );
    }
    final parts = parseInline(text);
    if (parts.length == 1 && !parts.first.code) return Text(text, style: base);
    final tint = theme.colorScheme.onSurface.withValues(alpha: 0.08);
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          for (final part in parts)
            part.code
                ? TextSpan(
                    // Schmale Leerzeichen geben der Hinterlegung etwas Luft.
                    text: ' ${part.text} ',
                    style: codeTextStyle.copyWith(
                      fontSize: (base.fontSize ?? 16) - 1,
                      height: base.height,
                      backgroundColor: tint,
                    ),
                  )
                : TextSpan(text: part.text),
        ],
      ),
    );
  }
}

/// Kasten mit Code in fester Zeichenbreite. Lange Zeilen lassen sich zur
/// Seite schieben, statt umzubrechen.
class CodeBlock extends StatelessWidget {
  const CodeBlock(this.code, {super.key});
  final String code;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppSpace.radiusSmall),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Text(
          code,
          style: codeTextStyle.copyWith(color: theme.colorScheme.onSurface),
        ),
      ),
    );
  }
}

/// Text aus Absätzen und Codeblöcken, siehe [parseBlocks].
class RichContent extends StatelessWidget {
  const RichContent(
    this.text, {
    super.key,
    this.style,
    this.codeAfterBlankLine = false,
  });

  final String text;
  final TextStyle? style;

  /// Ältere Schreibweise der Fragen: alles nach der ersten Leerzeile ist Code.
  final bool codeAfterBlankLine;

  @override
  Widget build(BuildContext context) {
    final parts = parseBlocks(text, codeAfterBlankLine: codeAfterBlankLine);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, part) in parts.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          if (part.code)
            CodeBlock(part.text)
          else
            // Absätze bleiben Absätze, einzelne Umbrüche darin auch.
            for (final (j, paragraph) in part.text.split('\n').indexed)
              Padding(
                padding: EdgeInsets.only(top: j == 0 ? 0 : 4),
                child: ContentText(paragraph, style: style),
              ),
        ],
      ],
    );
  }
}

/// Bild zu einer Frage, etwa ein UML- oder ER-Diagramm. Steht immer auf
/// hellem Grund, damit dunkle Linien auch im dunklen Design lesbar sind. Ein
/// Tipp öffnet es groß zum Zoomen.
class QuestionImage extends StatelessWidget {
  const QuestionImage({super.key, required this.asset, required this.label});
  final String asset;
  final String label;

  static Widget _picture(String asset, {BoxFit fit = BoxFit.contain}) =>
      asset.endsWith('.svg')
      ? SvgPicture.asset(asset, fit: fit)
      : Image.asset(asset, fit: fit);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      image: true,
      button: true,
      label: label,
      hint: context.l10n.imageZoomHint,
      child: GestureDetector(
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => _ImageViewer(asset: asset, label: label),
        ),
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 320),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppSpace.radiusSmall),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: ExcludeSemantics(child: _picture(asset)),
            ),
            const Positioned(
              right: 8,
              bottom: 8,
              child: Icon(
                Icons.zoom_out_map_rounded,
                size: 18,
                color: Color(0x99000000),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageViewer extends StatelessWidget {
  const _ImageViewer({required this.asset, required this.label});
  final String asset;
  final String label;

  @override
  Widget build(BuildContext context) => Dialog.fullscreen(
    backgroundColor: Colors.white,
    child: SafeArea(
      child: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              maxScale: 6,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Semantics(
                  image: true,
                  label: label,
                  child: QuestionImage._picture(asset),
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton.filledTonal(
              tooltip: context.l10n.close,
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Spickzettel eines Themas: Merksätze und Abschnitte mit Formeln, Syntax
/// und Notation.
class CheatSheetView extends StatelessWidget {
  const CheatSheetView({super.key, required this.topic, required this.color});
  final Topic topic;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, note) in topic.notes.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 9, right: 12),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(child: ContentText(note)),
              ],
            ),
          ),
        for (final (i, section) in topic.sheet.indexed) ...[
          SizedBox(height: i == 0 && topic.notes.isEmpty ? 0 : 20),
          Text(
            section.title,
            style: theme.textTheme.titleSmall!.copyWith(color: color),
          ),
          if (section.text != null) ...[
            const SizedBox(height: 6),
            RichContent(section.text!),
          ],
          if (section.code != null) ...[
            const SizedBox(height: 8),
            CodeBlock(section.code!),
          ],
        ],
      ],
    );
  }
}
