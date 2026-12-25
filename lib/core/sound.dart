import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'game_state.dart';

/// Music and effects. A sound that fails to load is skipped, it never stops the game.
abstract final class Sound {
  static const _effects = ['tap', 'tick', 'find', 'clue', 'wrong', 'coin', 'win', 'stamp', 'thunder', 'crunch', 'door', 'bark', 'hum_down', 'hum_down_low', 'hum_up', 'blip_low', 'blip_mid', 'blip_high', 'click', 'back', 'page', 'sting', 'crash', 'bell', 'heart', 'splash', 'horn'];
  static const _fullVolume = .5, _underVoice = .17;
  static final Map<String, AudioPlayer> _players = {};
  static final AudioPlayer _music = AudioPlayer();

  /// Everybody speaks with the phone's own voices, so speech adds nothing to the app size.
  /// Names are tried in order. Pitch and speed then make a person out of a voice.
  /// Most iPhones have only one natural male voice, so each list ends with a stylised one that nobody else on screen has.
  static const _narrator = _Role(['daniel', 'arthur', 'oliver', 'jamie'], male: true, pitch: .9, rate: .47);
  static const _roles = <String, _Role>{
    'nell': _Role(['ava', 'zoe', 'allison', 'samantha', 'nicky'], pitch: 1.14, rate: .52),
    'rose': _Role(['susan', 'samantha', 'nicky'], pitch: .74, rate: .47),
    'violet': _Role(['joelle', 'en-us.grandma'], pitch: .9, rate: .53),
    'vivian': _Role(['serena', 'kate', 'stephanie', 'martha', 'moira'], pitch: .92, rate: .45),
    'dolly': _Role(['joelle', 'nicky', 'tessa', 'samantha'], pitch: .96, rate: .57),
    'bea': _Role(['karen', 'catherine', 'matilda'], pitch: .78, rate: .49),
    'chet': _Role(['evan', 'aaron', 'tom', 'nathan', 'en-us.reed'], male: true, pitch: 1.08, rate: .57),
    'boone': _Role(['tom', 'aaron', 'nathan', 'evan', 'en-us.rocko'], male: true, pitch: .72, rate: .43),
    'preston': _Role(['nathan', 'evan', 'aaron', 'en-us.eddy'], male: true, pitch: 1.3, rate: .58),
    'grubb': _Role(['aaron', 'tom', 'evan', 'en-us.grandpa'], male: true, pitch: .84, rate: .44),
    'marsh': _Role(['lee', 'gordon', 'aaron', 'en-gb.eddy'], male: true, pitch: .95, rate: .51),
    'pemberton': _Role(['arthur', 'oliver', 'daniel'], male: true, pitch: .72, rate: .41),
    'duke': _Role(['oliver', 'arthur', 'en-gb.reed'], male: true, pitch: .78, rate: .42),
    'captain': _Role(['gordon', 'lee', 'nathan', 'aaron', 'en-gb.rocko'], male: true, pitch: 1.0, rate: .47),
  };
  static final FlutterTts _voice = FlutterTts();
  static bool _voiceReady = false, _started = false;
  static List<Map<String, String>> _all = const [];
  static final Map<_Role, Map<String, String>?> _cast = {};
  static String? _speaking, _speaker;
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
    await _try('voices', _openVoice);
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
    _all = [for (final v in (await _voice.getVoices as List? ?? const [])) if (v is Map) v.map((k, x) => MapEntry('$k', '$x'))];
    // A line that was cut off by the next one must not turn the music up again.
    _voice.setCompletionHandler(() => _started ? _quiet() : null);
    _voice.setErrorHandler((_) => _started ? _quiet() : null);
    _voiceReady = true;
    // The first card may already be waiting for its voice.
    final waiting = _speaking;
    if (waiting != null) say(waiting, _speaker);
  }

  /// The best voice on this phone for [role], or null when there is none that fits.
  static Map<String, String>? _find(_Role role) {
    int score(Map<String, String> v) {
      final locale = (v['locale'] ?? '').replaceAll('_', '-'), id = '${v['identifier'] ?? ''} ${v['name'] ?? ''}'.toLowerCase();
      if (!locale.startsWith('en-') || v['network_required'] == '1') return -1;
      final wish = role.names.indexWhere(id.contains);
      // The joke voices that come with iOS are never used, the stylised ones only when a role asks for them.
      if (id.contains('speech.synthesis') || (wish < 0 && id.contains('eloquence'))) return -1;
      final gender = v['gender'] == 'male' || v['gender'] == 'female' ? ((v['gender'] == 'male') == role.male ? 60 : 0) : 20;
      final quality = switch (v['quality']) { 'premium' => 25, 'enhanced' || 'very high' => 20, 'high' => 10, _ => 0 };
      return 1 + (wish < 0 ? 0 : 100 - wish * 8) + gender + quality + (locale == 'en-US' ? 4 : locale == 'en-GB' ? 2 : 0);
    }

    Map<String, String>? best;
    var top = 0;
    for (final v in _all) {
      final n = score(v);
      if (n > top) (best, top) = (v, n);
    }
    return best;
  }

  /// Words in capitals would be spelled letter by letter, so they are read as normal words.
  /// The jingle has its own recorded hum, so it is never read out.
  static String _readable(String text) => text.replaceAll(RegExp(r'Hm-hm-(HMM\?|hmm\.)'), '').replaceAllMapped(RegExp(r'\b[A-Z]{3,}\b'), (m) => m[0]!.toLowerCase());

  /// [who] says [text] while the music steps back. Null is the narrator.
  /// Returns the rough length in seconds, or null when voices are off or there is nothing to say.
  static double? say(String text, [String? who]) {
    final words = _readable(text);
    if (!_game.narrator || _paused || who == 'pony' || !words.contains(RegExp('[A-Za-z]'))) {
      hush();
      return null;
    }
    final role = _roles[who] ?? _narrator;
    _speaking = text;
    _speaker = who;
    _started = false;
    if (_voiceReady) {
      unawaited(_try('voice', () async {
        await _voice.stop();
        if (_speaking != text) return;
        await _music.setVolume(_musicVolume);
        final v = _cast.putIfAbsent(role, () => _find(role));
        if (v != null) await _voice.setVoice({'name': v['name'] ?? '', 'locale': v['locale'] ?? '', if (v['identifier'] != null) 'identifier': v['identifier']!});
        await _voice.setSpeechRate(role.rate);
        await _voice.setPitch(role.pitch);
        if (_speaking != text) return;
        _started = true;
        await _voice.speak(words);
      }));
    }
    return .5 + words.length / 15.5 * .47 / role.rate;
  }

  /// Stops the voice. With [text], only when that line is the one being read.
  static void hush([String? text]) {
    if (_speaking == null || (text != null && text != _speaking)) return;
    _quiet();
    unawaited(_try('voice stop', () async => await _voice.stop()));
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

/// How one person sounds: wished voice names, then pitch and speed.
class _Role {
  const _Role(this.names, {this.male = false, required this.pitch, required this.rate});
  final List<String> names;
  final bool male;
  final double pitch, rate;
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
