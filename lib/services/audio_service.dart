import 'package:audioplayers/audioplayers.dart';
import 'game_storage.dart';

class AudioService {
  static final _sfxFound = AudioPlayer();
  static final _sfxWin = AudioPlayer();
  static final _sfxLost = AudioPlayer();
  static final _bgMusic = AudioPlayer();

  // ── SFX ──────────────────────────────────────────────────────────────────────

  static Future<void> playFound() async {
    if (!GameStorage.isSoundEnabled()) return;
    try {
      await _sfxFound.play(AssetSource('sounds/found.mp3'));
    } catch (_) {}
  }

  static Future<void> playWin() async {
    if (!GameStorage.isSoundEnabled()) return;
    try {
      await _sfxWin.play(AssetSource('sounds/win.mp3'));
    } catch (_) {}
  }

  static Future<void> playLost() async {
    if (!GameStorage.isSoundEnabled()) return;
    try {
      await _sfxLost.play(AssetSource('sounds/lost.mp3'));
    } catch (_) {}
  }

  // ── Background Music ─────────────────────────────────────────────────────────

  static Future<void> startBgMusic() async {
    if (!GameStorage.isMusicEnabled()) return;
    try {
      await _bgMusic.setReleaseMode(ReleaseMode.loop);
      await _bgMusic.play(AssetSource('sounds/bg_music.mp3'));
    } catch (_) {}
  }

  static Future<void> stopBgMusic() async {
    try {
      await _bgMusic.stop();
    } catch (_) {}
  }

  static Future<void> pauseBgMusic() async {
    try {
      await _bgMusic.pause();
    } catch (_) {}
  }

  static Future<void> resumeBgMusic() async {
    if (!GameStorage.isMusicEnabled()) return;
    try {
      await _bgMusic.resume();
    } catch (_) {}
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────────

  static void dispose() {
    _sfxFound.dispose();
    _sfxWin.dispose();
    _sfxLost.dispose();
    _bgMusic.dispose();
  }
}
