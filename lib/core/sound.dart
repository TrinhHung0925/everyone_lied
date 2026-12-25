import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'game_state.dart';

/// Music and effects. A sound that fails to load is skipped, it never stops the game.
abstract final class Sound {
  static const _effects = ['tap', 'tick', 'find', 'clue', 'wrong', 'coin', 'win', 'stamp', 'thunder', 'crunch', 'door', 'bark', 'hum_down', 'hum_down_low', 'hum_up', 'blip_low', 'blip_mid', 'blip_high', 'click', 'back', 'page', 'sting', 'crash', 'bell', 'heart', 'splash'];
  static const _fullVolume = .5, _underVoice = .17;
  static final Map<String, AudioPlayer> _players = {};
  static final AudioPlayer _music = AudioPlayer();

  /// The narrator is the phone's own reading voice, so it adds nothing to the app size.
  static final FlutterTts _voice = FlutterTts();
  static bool _voiceReady = false;
  static String? _speaking;
  static double get _musicVolume => _speaking == null ? _fullVolume : _underVoice;
  static late GameState _game;
  static String? _wanted, _playing;
  static bool _paused = false, _musicOn = true, _switching = false;

  static Future<void> open(GameState game) async {
    _game = game;
    _musicOn = game.music;
    game.addListener(_settingsChanged);
    WidgetsBinding.instance.addObserver(_Watcher());
    // Each step stands alone, so one failure cannot silence the rest of the game.
    // "Ambient" follows the silent switch and already mixes with the player's own music.
    // iOS rejects the mixWithOthers option on top of it.
    await _try('audio settings', () => AudioPlayer.global.setAudioContext(AudioContext(
          iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient, options: const {}),
          android: const AudioContextAndroid(usageType: AndroidUsageType.game, contentType: AndroidContentType.sonification, audioFocus: AndroidAudioFocus.none),
        )));
    await _try('music loop', () => _music.setReleaseMode(ReleaseMode.loop));
    await _try('narrator', _openVoice);
    await Future.wait([
      for (final id in _effects)
        _try(id, () async {
          final p = AudioPlayer();
          await p.setPlayerMode(PlayerMode.lowLatency);
          await p.setReleaseMode(ReleaseMode.stop);
          await p.setSource(AssetSource('audio/$id.wav'));
          _players[id] = p;
        }),
    ]);
  }

  static Future<void> _try(String what, Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (e) {
      debugPrint('Sound: $what failed: $e');
    }
  }

  static Future<void> _openVoice() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // Keep the sound session open after each line, or the music would stop with the voice.
      await _voice.autoStopSharedSession(false);
    }
    await _voice.setLanguage('en-US');
    final all = [for (final v in (await _voice.getVoices as List? ?? const [])) if (v is Map) v.map((k, x) => MapEntry('$k', '$x'))];
    int score(Map<String, String> v) {
      final locale = (v['locale'] ?? '').replaceAll('_', '-'), id = (v['identifier'] ?? v['name'] ?? '').toLowerCase();
      if (!locale.startsWith('en-') || v['network_required'] == '1') return -1;
      // Skip the robot and joke voices that come with iOS.
      if (id.contains('eloquence') || id.contains('speech.synthesis')) return -1;
      final quality = switch (v['quality']) { 'premium' => 40, 'enhanced' || 'very high' => 30, 'high' => 15, _ => 0 };
      // A dry British gentleman is best, then any male voice.
      final fit = id.contains('daniel') ? 14 : v['gender'] == 'male' ? 10 : 0;
      return 1 + quality + fit + (locale == 'en-GB' ? 6 : locale == 'en-US' ? 4 : 0);
    }

    all.sort((a, b) => score(b) - score(a));
    if (all.isNotEmpty && score(all.first) > 0) {
      final v = all.first;
      await _voice.setVoice({'name': v['name'] ?? '', 'locale': v['locale'] ?? '', if (v['identifier'] != null) 'identifier': v['identifier']!});
    }
    await _voice.setSpeechRate(.47);
    await _voice.setPitch(.9);
    _voice.setCompletionHandler(_quiet);
    _voice.setErrorHandler((_) => _quiet());
    _voiceReady = true;
    // The first card may already be waiting for its voice.
    final waiting = _speaking;
    if (waiting != null) say(waiting);
  }

  /// Words in capitals would be spelled letter by letter, so they are read as normal words.
  static String _readable(String text) => text.replaceAll('Hm-hm-HMM?', '').replaceAllMapped(RegExp(r'\b[A-Z]{3,}\b'), (m) => m[0]!.toLowerCase());

  /// The narrator reads [text] while the music steps back. Returns the rough length in seconds, or null when the voice is off.
  static double? say(String text) {
    if (!_game.narrator || _paused) {
      hush();
      return null;
    }
    _speaking = text;
    if (_voiceReady) {
      unawaited(_try('narrator', () async {
        await _voice.stop();
        if (_speaking != text) return;
        await _music.setVolume(_musicVolume);
        await _voice.speak(_readable(text));
      }));
    }
    return .5 + text.length / 15.5;
  }

  /// Stops the narrator. With [text], only when that line is the one being read.
  static void hush([String? text]) {
    if (_speaking == null || (text != null && text != _speaking)) return;
    _quiet();
    unawaited(_try('narrator stop', () async => await _voice.stop()));
  }

  static void _quiet() {
    _speaking = null;
    if (!_switching) unawaited(_try('music volume', () => _music.setVolume(_musicVolume)));
  }

  static Future<void> play(String id, {double volume = 1}) async {
    final p = _players[id];
    if (p == null || !_game.sounds || _paused) return;
    try {
      await p.stop();
      await p.setVolume(volume);
      await p.resume();
    } on Object catch (e) {
      debugPrint('Sound $id failed: $e');
    }
  }

  /// Changes the tune with a short fade. Asking for the current one does nothing.
  static void music(String? name) {
    if (_wanted == name) return;
    _wanted = name;
    unawaited(_switch());
  }

  static void _settingsChanged() {
    if (_game.music == _musicOn) return;
    _musicOn = _game.music;
    unawaited(_switch());
  }

  static String? get _target => _musicOn && !_paused ? _wanted : null;

  static Future<void> _switch() async {
    if (_switching) return;
    _switching = true;
    try {
      while (_playing != _target) {
        final next = _target;
        if (_playing != null) {
          for (var v = _musicVolume; v > 0 && !_paused; v -= .07) {
            await _music.setVolume(v);
            await Future<void>.delayed(const Duration(milliseconds: 45));
          }
          await _music.stop();
        }
        _playing = next;
        if (next != null) await _music.play(AssetSource('audio/music_$next.wav'), volume: _musicVolume);
      }
    } on Object catch (e) {
      debugPrint('Music failed: $e');
      _playing = _target;
    } finally {
      _switching = false;
    }
  }
}

/// Goes quiet when the player leaves the app.
class _Watcher with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final away = state == AppLifecycleState.paused || state == AppLifecycleState.hidden || state == AppLifecycleState.detached;
    if (away == Sound._paused) return;
    Sound._paused = away;
    if (away) {
      Sound.hush();
      // Pictures not on screen are dropped, so iOS is less likely to close the game in the background.
      PaintingBinding.instance.imageCache.clear();
    }
    unawaited(Sound._switch());
  }
}
