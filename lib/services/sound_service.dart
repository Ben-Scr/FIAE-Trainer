import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Die kurzen Töne der Oberfläche. Die Dateien liegen unter assets/sounds/.
enum UiSound {
  /// Eine Antwortmöglichkeit wurde angetippt.
  select,

  /// Die Antwort war richtig.
  correct,

  /// Die Antwort war falsch.
  wrong,

  /// Eine Lernsitzung oder Testprüfung ist abgeschlossen.
  complete,
}

abstract class SoundService {
  Future<void> play(UiSound sound);
}

/// Für Tests und als Vorgabe: spielt nichts ab.
class NoopSoundService implements SoundService {
  @override
  Future<void> play(UiSound sound) async {}
}

class AudioSoundService implements SoundService {
  final Map<UiSound, AudioPlayer> _players = {};
  bool _configured = false;

  Future<void> _configure() async {
    if (_configured) return;
    _configured = true;
    // Die Töne sollen laufende Musik oder Podcasts nicht unterbrechen.
    await AudioPlayer.global.setAudioContext(
      AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
    );
  }

  @override
  Future<void> play(UiSound sound) async {
    // Ein Ton ist nie so wichtig, dass sein Fehler die App stören darf.
    try {
      await _configure();
      final player = _players[sound] ??= AudioPlayer();
      await player.stop();
      await player.play(
        AssetSource('sounds/${sound.name}.wav'),
        mode: PlayerMode.lowLatency,
      );
    } on Object catch (error) {
      debugPrint('Ton ${sound.name} konnte nicht abgespielt werden: $error');
    }
  }
}
