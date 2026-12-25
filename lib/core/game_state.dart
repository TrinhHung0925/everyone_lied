import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'sound.dart';

abstract final class Prices {
  static const startCoins = 60;
  static const hint = 20;
  static const roomReward = 30;
  static const caughtReward = 25;
  static const bonusReward = 15;
  static const heartRefill = 30;
  static const chapterReward = 40;
}

/// Everything the game remembers. Saved after every change.
class GameState extends ChangeNotifier {
  GameState._(this._prefs);
  static const _key = 'everyone_lied_save_v1';

  /// Goes up when chapters move. An older save restarts its chapter at the new place.
  static const _storyVersion = 2;
  static const _movedTo = [0, 1, 2, 4, 6, 7];
  final SharedPreferences _prefs;

  int chapter = 0;
  int beat = 0;
  int coins = Prices.startCoins;
  int furthest = 0;
  bool haptics = true, sounds = true, music = true, narrator = true;
  bool started = false;
  Set<String> clues = {};
  Set<String> stars = {};
  Set<String> endings = {};
  Map<String, String> choices = {};
  String lastRoom = '';

  static Future<GameState> open() async {
    final s = GameState._(await SharedPreferences.getInstance());
    final raw = s._prefs.getString(_key);
    if (raw != null) {
      try {
        s._read(jsonDecode(raw) as Map<String, dynamic>);
      } on Object catch (e) {
        debugPrint('Save could not be read, starting fresh: $e');
      }
    }
    return s;
  }

  void _read(Map<String, dynamic> m) {
    Set<String> set(String k) => {...(m[k] as List? ?? const []).cast<String>()};
    chapter = m['chapter'] as int? ?? 0;
    beat = m['beat'] as int? ?? 0;
    coins = m['coins'] as int? ?? Prices.startCoins;
    furthest = m['furthest'] as int? ?? 0;
    haptics = m['haptics'] as bool? ?? true;
    sounds = m['sounds'] as bool? ?? true;
    music = m['music'] as bool? ?? true;
    narrator = m['narrator'] as bool? ?? true;
    started = m['started'] as bool? ?? false;
    lastRoom = m['lastRoom'] as String? ?? '';
    clues = set('clues');
    stars = set('stars');
    endings = set('endings');
    choices = (m['choices'] as Map? ?? const {}).cast<String, String>();
    if ((m['story'] as int? ?? 1) < 2) {
      int moved(int c) => _movedTo[c.clamp(0, _movedTo.length - 1)];
      final paid = [for (var c = 0; c < _movedTo.length; c++) if (choices.remove('paid_chapter_${c + 1}') != null) moved(c)];
      for (final c in paid) {
        choices['paid_chapter_${c + 1}'] = '1';
      }
      chapter = moved(chapter);
      furthest = moved(furthest);
      beat = 0;
    }
  }

  void _save() {
    notifyListeners();
    _prefs.setString(
      _key,
      jsonEncode({
        'story': _storyVersion,
        'chapter': chapter,
        'beat': beat,
        'coins': coins,
        'furthest': furthest,
        'haptics': haptics,
        'sounds': sounds,
        'music': music,
        'narrator': narrator,
        'started': started,
        'lastRoom': lastRoom,
        'clues': clues.toList(),
        'stars': stars.toList(),
        'endings': endings.toList(),
        'choices': choices,
      }),
    );
  }

  void goTo(int c, int b) {
    chapter = c;
    beat = b;
    started = true;
    if (c > furthest) furthest = c;
    _save();
  }

  void addClue(String id) {
    if (clues.add(id)) _save();
  }

  void addStar(String id) {
    if (stars.add(id)) _save();
  }

  void addEnding(String id) {
    if (endings.add(id)) _save();
  }

  void choose(String id, String option) {
    choices[id] = option;
    _save();
  }

  void enterRoom(String id) {
    lastRoom = id;
    _save();
  }

  void earn(int n) {
    coins += n;
    _save();
  }

  bool spend(int n) {
    if (coins < n) return false;
    coins -= n;
    _save();
    return true;
  }

  void toggleHaptics() {
    haptics = !haptics;
    _save();
  }

  void toggleSounds() {
    sounds = !sounds;
    _save();
  }

  void toggleMusic() {
    music = !music;
    _save();
  }

  void toggleNarrator() {
    narrator = !narrator;
    _save();
  }

  /// A new story. Coins, stars and endings stay with the player.
  void newGame() {
    chapter = 0;
    beat = 0;
    furthest = 0;
    lastRoom = '';
    clues = {};
    choices = {};
    started = true;
    _save();
  }

  void tick() {
    Sound.play('tick');
    if (haptics) HapticFeedback.selectionClick();
  }

  void thud() => haptics ? HapticFeedback.heavyImpact() : null;
  void tap([String sound = 'click']) {
    Sound.play(sound);
    if (haptics) HapticFeedback.lightImpact();
  }
}

class Game extends InheritedNotifier<GameState> {
  const Game({super.key, required GameState state, required super.child}) : super(notifier: state);
  static GameState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<Game>()!.notifier!;
  static GameState read(BuildContext context) => context.getInheritedWidgetOfExactType<Game>()!.notifier!;
}
