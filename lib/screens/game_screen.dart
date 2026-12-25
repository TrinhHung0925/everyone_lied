import 'package:flutter/material.dart';
import '../content/cast.dart';
import '../content/rooms.dart';
import '../content/story.dart' show caseTwoAt, story;
import '../core/assets.dart';
import '../core/game_state.dart';
import '../core/models.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/ambient.dart';
import '../widgets/character.dart';
import '../widgets/sprite.dart';
import '../widgets/ui.dart';
import 'accuse_view.dart';
import 'case_board.dart';
import 'ending_view.dart';
import 'map_view.dart';
import 'notebook.dart';
import 'question_view.dart';
import 'scene_view.dart';
import 'search_view.dart';

/// Plays the story beat by beat from the saved place.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _titleSeen = false, _inRoom = false;
  String? _ending;
  Chapter? _closing;

  /// The chapter whose lock breaks on the case board right now.
  int? _unlocking;
  String _warm = '';

  /// [from] is the beat that finished. A view that is already fading out cannot move the story twice.
  void _next(String from) {
    final game = Game.read(context);
    if (from != '${game.chapter}_${game.beat}') return;
    final beats = story[game.chapter].beats;
    _inRoom = false;
    if (game.beat + 1 < beats.length) {
      game.goTo(game.chapter, game.beat + 1);
    } else if (game.chapter + 1 < story.length) {
      Sound.play('win');
      setState(() => _closing = story[game.chapter]);
    } else {
      Sound.play('win');
      _end('end_two');
    }
  }

  /// From the true ending of case one straight to the ship.
  void _nextCase() {
    final game = Game.read(context);
    _ending = null;
    _titleSeen = false;
    if (caseTwoAt > game.furthest) _unlocking = caseTwoAt;
    game.goTo(caseTwoAt, 0);
  }

  void _nextChapter() {
    final game = Game.read(context);
    if (_closing != story[game.chapter]) return;
    final paid = 'paid_chapter_${game.chapter + 1}';
    if (!game.choices.containsKey(paid)) {
      Sound.play('coin');
      game.choose(paid, '1');
      game.earn(Prices.chapterReward);
    }
    _closing = null;
    _titleSeen = false;
    if (game.chapter + 1 > game.furthest) _unlocking = game.chapter + 1;
    game.goTo(game.chapter + 1, 0);
  }

  /// Loads the pictures of the next beat early, so a cut never shows an empty frame.
  void _warmUp(Chapter chapter, int index) {
    final ids = <String>{};
    for (final beat in chapter.beats.skip(index).take(2)) {
      switch (beat) {
        case SceneBeat b:
          ids.add(Art.scene(b.art));
        case ChoiceBeat b:
          ids.add(b.art);
        case SearchBeat b:
          ids.addAll([rooms[b.roomId]!.map, 'rooms/${b.roomId}', for (final item in (Art.spots[b.roomId] ?? const {}).keys) Art.item(b.roomId, item)]);
        case QuestionBeat b:
          ids.add('rooms/${b.roomId}');
        case AccuseBeat _:
          ids.add('scenes/ch6_4_return');
      }
    }
    for (final id in ids) {
      precacheImage(AssetImage(Art.path(id)), context, onError: (_, _) {});
    }
  }

  /// The tune that fits this moment of the story.
  String _tune(Chapter chapter, Beat beat) {
    if (_ending != null) return _ending == 'end_true' || _ending == 'end_two' ? 'warm' : 'mansion';
    return switch (beat) {
      SearchBeat _ => 'search',
      QuestionBeat _ || AccuseBeat _ => 'tense',
      SceneBeat b => b.tune,
      ChoiceBeat _ => 'mansion',
    };
  }

  void _home() => Navigator.of(context).maybePop();

  void _end(String id) {
    Game.read(context).addEnding(id);
    setState(() => _ending = id);
  }

  @override
  Widget build(BuildContext context) {
    final game = Game.of(context);
    final chapter = story[game.chapter.clamp(0, story.length - 1)];
    final index = game.beat.clamp(0, chapter.beats.length - 1);
    final beat = chapter.beats[index];
    final place = '${chapter.number - 1}_$index';

    Sound.music(_tune(chapter, beat));
    if (_warm != place) {
      _warm = place;
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _warmUp(chapter, index) : null);
    }

    final Widget view;
    if (_ending != null) {
      view = EndingView(_ending!, key: ValueKey(_ending), onAgain: () => setState(() => _ending = null), onHome: _home, onNextCase: _ending == 'end_true' ? _nextCase : null);
    } else if (_closing != null) {
      view = ChapterDone(chapter, story[game.chapter + 1], key: ValueKey('done_${chapter.number}'), onNext: _nextChapter, onHome: _home);
    } else if (_unlocking != null) {
      view = CaseBoard(key: ValueKey('board_$_unlocking'), unlock: _unlocking, onOpen: () => setState(() => _unlocking = null), onHome: _home);
    } else if (index == 0 && !_titleSeen) {
      view = ChapterTitle(chapter, key: ValueKey('title_${chapter.number}'), onDone: () => setState(() => _titleSeen = true));
    } else {
      view = switch (beat) {
        SceneBeat b => SceneView(b, key: ValueKey(place), onDone: () {
            if (b.giveClue != null) game.addClue(b.giveClue!);
            _next(place);
          }),
        ChoiceBeat b => ChoiceScene(b,
            key: ValueKey(place),
            onDone: (o) {
              game.choose(b.id, o.id);
              _next(place);
            }),
        SearchBeat b when !_inRoom => MapView(
            key: ValueKey('map_$place'),
            room: rooms[b.roomId]!,
            chapter: chapter,
            beat: index,
            onEnter: () => setState(() => _inRoom = true),
            onHome: _home,
            onNotebook: () => openNotebook(context),
          ),
        SearchBeat b => SearchView(rooms[b.roomId]!, key: ValueKey(place), onDone: () => _next(place), onLeave: () => setState(() => _inRoom = false)),
        QuestionBeat b => QuestionView(b, key: ValueKey(place), onDone: () => _next(place), onHome: _home),
        AccuseBeat _ => AccuseView(key: ValueKey(place), onEnding: _end),
      };
    }
    return Scaffold(
      backgroundColor: C.ink,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 520),
        switchInCurve: const Interval(.45, 1),
        switchOutCurve: const Interval(.45, 1),
        layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
        child: view,
      ),
    );
  }
}

class ChapterTitle extends StatefulWidget {
  const ChapterTitle(this.chapter, {super.key, required this.onDone});
  final Chapter chapter;
  final VoidCallback onDone;

  /// What the narrator reads on the chapter card.
  static String spoken(Chapter c) => 'Chapter ${c.number}. ${c.title}. ${c.tease}';
  @override
  State<ChapterTitle> createState() => _ChapterTitleState();
}

class _ChapterTitleState extends State<ChapterTitle> {
  Chapter get chapter => widget.chapter;
  VoidCallback get onDone => widget.onDone;

  @override
  void initState() {
    super.initState();
    Sound.play('bell', volume: .6);
    Sound.say(ChapterTitle.spoken(chapter));
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Game.read(context).tap();
          onDone();
        },
        child: Stack(fit: StackFit.expand, children: [
          DriftArt(chapter.cover, dim: .5),
          const Storm(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutBack,
                  builder: (_, v, child) => Opacity(opacity: v.clamp(0, 1), child: Transform.rotate(angle: (1 - v) * -.14, child: Transform.scale(scale: 1.35 - .35 * v, child: child))),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    SizedBox(
                      width: 320,
                      height: 472,
                      child: Stack(children: [
                        const Positioned.fill(child: Pic('ui/chapter_card', width: 320, height: 472, fit: BoxFit.fill)),
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(42, 52, 42, 46),
                            child: Column(children: [
                              Text('CHAPTER ${chapter.number}', style: T.typed.copyWith(fontSize: 18, letterSpacing: 3, color: C.crimson)),
                              const Spacer(),
                              Text(chapter.title, textAlign: TextAlign.center, style: T.title.copyWith(fontSize: 40, color: C.woodDark)),
                              const SizedBox(height: 14),
                              Text(chapter.tease, textAlign: TextAlign.center, style: T.body.copyWith(fontFamily: 'Playfair', fontStyle: FontStyle.italic, fontSize: 18, color: const Color(0xFF6B3A22))),
                              const Spacer(),
                              Sprite(Art.anims.containsKey(chapter.mascot) ? chapter.mascot : 'anim/biscuit_suspicious', height: 118),
                            ]),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    const GameText('Tap to begin', size: 22, color: C.goldLight),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      );
}

/// Who cracked in this chapter, the reward, and a taste of the next one.
class ChapterDone extends StatelessWidget {
  const ChapterDone(this.chapter, this.next, {super.key, required this.onNext, required this.onHome});
  final Chapter chapter, next;
  final VoidCallback onNext, onHome;
  @override
  Widget build(BuildContext context) {
    final game = Game.of(context);
    final liars = [for (final b in chapter.beats) if (b is QuestionBeat) b.who];
    final rooms = [for (final b in chapter.beats) if (b is SearchBeat) b.roomId];
    final lit = [for (final r in rooms) for (final s in ['all', 'nohint']) if (game.stars.contains('${r}_$s')) s].length + [for (final b in chapter.beats) if (b is QuestionBeat && game.stars.contains(b.id)) b].length;
    final paid = game.choices.containsKey('paid_chapter_${chapter.number}');
    return Stack(fit: StackFit.expand, children: [
      DriftArt('rooms/${rooms.last}', dim: .6),
      const Dust(count: 20),
      const IgnorePointer(child: Sprite('fx/confetti', loop: false, alignment: Alignment.topCenter)),
      SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Panel(
                title: 'Chapter ${chapter.number} done!',
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(liars.isEmpty ? 'Everyone is still lying' : liars.length == 1 ? 'One liar down' : '${liars.length} liars down', style: T.heading.copyWith(color: C.goldLight)),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (final (i, id) in liars.indexed)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: Duration(milliseconds: 500 + 260 * i),
                          curve: Curves.easeOutBack,
                          builder: (_, v, child) => Transform.scale(scale: v, child: child),
                          child: Column(children: [Portrait(id, 'caught', height: 118), SizedBox(width: 104, height: 30, child: Center(child: Plate(cast[id]!.name, size: 15, height: 30)))]),
                        ),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Pic('ui/star_full', width: 34, height: 34),
                    const SizedBox(width: 6),
                    Text('$lit/${rooms.length * 2 + liars.length}', style: T.heading),
                    if (!paid) ...[const SizedBox(width: 22), const Pic('ui/coin', width: 34, height: 34), const SizedBox(width: 6), Text('+${Prices.chapterReward}', style: T.heading.copyWith(color: C.goldLight))],
                  ]),
                  const SizedBox(height: 14),
                  Paper(
                    angle: -.012,
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(children: [
                        Text('NEXT', style: T.typed.copyWith(fontSize: 13, color: C.crimson, letterSpacing: 2)),
                        Text(next.title, textAlign: TextAlign.center, style: T.heading.copyWith(color: C.woodDark)),
                        const SizedBox(height: 4),
                        Text(next.tease, textAlign: TextAlign.center, style: T.hand.copyWith(fontSize: 21)),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 10),
                  GameButton('Next chapter', wide: true, icon: 'magnifier', onTap: onNext),
                  GameButton('Take a break', wide: true, small: true, tone: Tone.dark, onTap: onHome),
                ]),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}
