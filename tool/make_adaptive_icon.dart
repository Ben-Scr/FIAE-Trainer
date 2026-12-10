// Erzeugt aus tool/icon/app_icon.png (deckendes Icon) und tool/icon/logo.png
// (freigestelltes Symbol) die Ebenen für das adaptive Android-Icon:
//
//  - adaptive_background.png  Farbverlauf für das adaptive Android-Icon
//  - adaptive_foreground.png  freigestelltes Symbol in der sicheren Zone
//  - adaptive_monochrome.png  einfarbige Silhouette für Android-Themed-Icons
//
// Aufruf: dart run tool/make_adaptive_icon.dart
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Anteil der Ebene, den das Symbol einnimmt. flutter_launcher_icons rückt
/// die Ebene zusätzlich um 16 % ein, damit bleibt es in der sicheren Zone.
const _foregroundFill = 0.84;

void main() {
  final icon = img.decodePng(File('tool/icon/app_icon.png').readAsBytesSync())!;
  final logo = _trim(
    img
        .decodePng(File('tool/icon/logo.png').readAsBytesSync())!
        .convert(numChannels: 4),
  );
  final w = icon.width;
  final h = icon.height;

  // Eckfarben des Verlaufs aus dem Icon messen.
  List<double> average(int x0, int y0) {
    var r = 0.0, g = 0.0, b = 0.0;
    const size = 24;
    for (var y = y0; y < y0 + size; y++) {
      for (var x = x0; x < x0 + size; x++) {
        final p = icon.getPixel(x, y);
        r += p.r;
        g += p.g;
        b += p.b;
      }
    }
    const n = size * size;
    return [r / n, g / n, b / n];
  }

  final from = average(8, 8);
  final to = average(w - 32, h - 32);

  final background = img.Image(width: w, height: h, numChannels: 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final t = (x + y) / (w + h - 2);
      background.setPixelRgba(
        x,
        y,
        (from[0] + (to[0] - from[0]) * t).round(),
        (from[1] + (to[1] - from[1]) * t).round(),
        (from[2] + (to[2] - from[2]) * t).round(),
        255,
      );
    }
  }

  final foreground = _centered(logo, w, _foregroundFill);

  // Silhouette: Karten weiß, der gelb-orange Blitz wird ausgespart, damit
  // das Motiv auch einfarbig erkennbar bleibt.
  final monochrome = img.Image(width: w, height: h, numChannels: 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = foreground.getPixel(x, y);
      // Blitz: viel Rot, wenig Blau. Weicher Übergang gegen Treppchen.
      final warmth = ((p.r - p.b) - 60) / 60;
      final keep = 1 - warmth.clamp(0.0, 1.0);
      monochrome.setPixelRgba(x, y, 255, 255, 255, (p.a * keep).round());
    }
  }

  File('tool/icon/adaptive_background.png')
      .writeAsBytesSync(img.encodePng(background));
  File('tool/icon/adaptive_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  File('tool/icon/adaptive_monochrome.png')
      .writeAsBytesSync(img.encodePng(monochrome));
  stdout.writeln('Verlauf von $from nach $to, Ebenen geschrieben.');
}

/// Schneidet den transparenten Rand ab.
img.Image _trim(img.Image source) {
  var x0 = source.width, y0 = source.height, x1 = -1, y1 = -1;
  for (var y = 0; y < source.height; y++) {
    for (var x = 0; x < source.width; x++) {
      if (source.getPixel(x, y).a > 8) {
        x0 = math.min(x0, x);
        y0 = math.min(y0, y);
        x1 = math.max(x1, x);
        y1 = math.max(y1, y);
      }
    }
  }
  return img.copyCrop(
    source,
    x: x0,
    y: y0,
    width: x1 - x0 + 1,
    height: y1 - y0 + 1,
  );
}

/// Setzt [logo] mittig auf eine transparente quadratische Fläche der Kantenlänge
/// [size]; die längere Seite des Logos füllt den Anteil [fill].
img.Image _centered(img.Image logo, int size, double fill) {
  final scale = size * fill / math.max(logo.width, logo.height);
  final scaled = img.copyResize(
    logo,
    width: (logo.width * scale).round(),
    height: (logo.height * scale).round(),
    interpolation: img.Interpolation.cubic,
  );
  final canvas = img.Image(width: size, height: size, numChannels: 4);
  for (var y = 0; y < scaled.height; y++) {
    for (var x = 0; x < scaled.width; x++) {
      canvas.setPixel(
        x + (size - scaled.width) ~/ 2,
        y + (size - scaled.height) ~/ 2,
        scaled.getPixel(x, y),
      );
    }
  }
  return canvas;
}
