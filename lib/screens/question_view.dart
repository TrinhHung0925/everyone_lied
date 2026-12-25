import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../content/cast.dart';
import '../content/clues.dart';
import '../core/assets.dart';
import '../core/game_state.dart';
import '../core/models.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/character.dart';
import '../widgets/dialogue.dart';
import '../widgets/skin.dart';
import '../widgets/sprite.dart';
import '../widgets/ui.dart';
import 'notebook.dart';
import 'scene_view.dart';

/// Read four statements. One of them is a lie: show the clue that breaks it.
class QuestionView extends StatefulWidget {
  const QuestionView(this.beat, {super.key, required this.onDone, required this.onHome});
  final QuestionBeat beat;
  final VoidCallback onDone, onHome;
  @override
  State<QuestionView> createState() => _QuestionViewState();
}

class _QuestionViewState extends State<QuestionView> with SingleTickerProviderStateMixin {
  static const _maxHearts = 3;
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  final _broken = <int>{};
  int _i = 0, _hearts = _maxHearts, _wrong = 0;
  bool _clean = true, _stamp = false;
  List<Line>? _talk;
  VoidCallback _after = () {};
  String? _mood;

  QuestionBeat get _q => widget.beat;
  Statement get _s => _q.statements[_i];
  String get _art => 'rooms/${_q.roomId}';

  @override
  void initState() {
    super.initState();
    _play(_q.intro, () => _listen());
  }

  @override
  void dispose() {
    Sound.hush(_s.text);
    _shake.dispose();
    super.dispose();
  }

  void _play(List<Line> lines, VoidCallback after) {
    _talk = lines;
    _after = after;
  }

  /// Back to the statements. The person says the one on the paper.
  void _listen() {
    setState(() => _talk = null);
    Sound.say(_s.text, _q.who);
  }

  void _move(int d) {
    Game.read(context).tick();
    setState(() {
      _i = (_i + d) % _q.statements.length;
      _mood = null;
    });
    Sound.say(_s.text, _q.who);
  }

  void _press() => setState(() => _play(_s.press, () => _listen()));

  Future<void> _show() async {
    final id = await pickClue(context, title: 'Which clue breaks this?', action: 'Show this!');
    if (id == null || !mounted) return;
    if (!_broken.contains(_i) && _s.brokenBy(id)) return _caught();
    _miss(id);
  }

  void _miss(String id) {
    final game = Game.read(context);
    // Showing the right clue on a statement that is already broken costs nothing.
    if (_broken.contains(_i) && _s.brokenBy(id)) {
      return setState(() => _play([Line(_q.who, 'You already got me on that one!', 'angry')], () => _listen()));
    }
    game.thud();
    Sound.play('wrong');
    final replies = cast[_q.who]!.wrong;
    setState(() {
      _hearts--;
      _clean = false;
      _play([
        Line(_q.who, replies[_wrong++ % replies.length], 'smug'),
        if (_hearts == 1) const Line('nell', 'One more mistake and I\'m out of here. Think, Nell. Which line can I PROVE is false?', 'sad'),
      ], () {
        _hearts == 0 ? setState(() => _talk = null) : _listen();
        if (_hearts == 0) _lost();
      });
    });
    _shake.forward(from: 0);
  }

  Future<void> _lost() async {
    final again = await showCard<bool>(
      context,
      dismissible: false,
      (c) => Panel(
        title: 'Talk over!',
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Pic('ui/heart_broken', height: 86),
          const SizedBox(height: 8),
          Text('${cast[_q.who]!.name} walked out', textAlign: TextAlign.center, style: T.heading),
          const SizedBox(height: 6),
          Text('Pay to calm things down and keep your place, or start the talk over for free.', textAlign: TextAlign.center, style: T.body.copyWith(fontSize: 15)),
          const SizedBox(height: 16),
          Builder(builder: (c) {
            final can = Game.of(c).coins >= Prices.heartRefill;
            return GameButton('Keep going  (${Prices.heartRefill} coins)', wide: true, icon: 'heart', onTap: can ? () => Navigator.pop(c, false) : null);
          }),
          GameButton('Start over', wide: true, tone: Tone.dark, onTap: () => Navigator.pop(c, true)),
        ]),
      ),
    );
    if (!mounted) return;
    if (again == false) Game.read(context).spend(Prices.heartRefill);
    setState(() {
      _hearts = _maxHearts;
      if (again ?? true) {
        _broken.clear();
        _i = 0;
      }
    });
    Sound.say(_s.text, _q.who);
  }

  void _caught() {
    final game = Game.read(context);
    game.thud();
    Sound.hush();
    Sound.play('stamp');
    final s = _s;
    setState(() {
      _broken.add(_i);
      _stamp = true;
      _mood = 'shocked';
    });
    _shake.forward(from: 0);
    Timer(const Duration(milliseconds: 1700), () {
      if (!mounted) return;
      // Paid once per case, so starting over cannot farm coins.
      final paid = 'paid_${_q.id}_$_i';
      if (!game.choices.containsKey(paid)) {
        game.choose(paid, '1');
        Sound.play('coin');
        game.earn(s.bonus ? Prices.bonusReward : Prices.caughtReward);
      }
      setState(() {
        _stamp = false;
        _mood = null;
        _play(s.caught, () {
          final got = _broken.where((k) => !_q.statements[k].bonus && _q.statements[k].clue != null).length;
          got >= _q.needed ? setState(() => _play(_q.outro, _finish)) : _listen();
        });
      });
    });
  }

  void _finish() {
    final game = Game.read(context);
    if (_clean) game.addStar(_q.id);
    Sound.play('win');
    showCard<void>(context, (c) => _Cracked(who: _q.who, clean: _clean), dismissible: false).then((_) => mounted ? widget.onDone() : null);
  }

  @override
  Widget build(BuildContext context) {
    final talk = _talk;
    final body = talk != null
        ? DialoguePlayer(
            key: ValueKey(identityHashCode(talk)),
            lines: talk,
            onDone: _after,
            stage: (_, line, talking) => RoomStage(art: _art, who: line.who ?? _q.who, mood: line.mood, talking: talking),
          )
        : _asking(context);
    return AnimatedBuilder(
      animation: _shake,
      builder: (_, child) {
        final k = (1 - _shake.value) * (_shake.isAnimating ? 1 : 0);
        return Transform.translate(offset: Offset(sin(_shake.value * 42) * 12 * k, cos(_shake.value * 36) * 7 * k), child: child);
      },
      child: Stack(fit: StackFit.expand, children: [body, if (_stamp) const LieStamp()]),
    );
  }

  Widget _asking(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final person = cast[_q.who]!;
    final broken = _broken.contains(_i);
    return Stack(fit: StackFit.expand, children: [
      RoomStage(art: _art, who: _q.who, mood: _mood ?? (broken ? 'caught' : _s.mood), lift: 300),
      Positioned(
        top: pad.top + 6,
        left: 10,
        right: 10,
        child: Row(children: [
          IconPress('home', label: 'Main menu', onTap: widget.onHome),
          Expanded(
            child: Column(children: [
              Plate(person.name),
              const SizedBox(height: 3),
              Text(person.role, textAlign: TextAlign.center, style: T.small.copyWith(color: C.goldLight, shadows: const [Shadow(blurRadius: 6, color: Colors.black)])),
            ]),
          ),
          Semantics(
            label: '$_hearts tries left',
            child: Row(children: [for (var k = 0; k < _maxHearts; k++) Pic(k < _hearts ? 'ui/heart' : 'ui/heart_broken', width: 26, height: 26)]),
          ),
        ]),
      ),
      Positioned(
        left: 12,
        right: 12,
        bottom: pad.bottom + 12,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: GestureDetector(
              onHorizontalDragEnd: (d) {
                final vx = d.primaryVelocity ?? 0;
                if (vx.abs() > 120) _move(vx < 0 ? 1 : -1);
              },
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  child: Paper(
                    key: ValueKey(_i),
                    angle: _i.isEven ? -.008 : .008,
                    padding: const EdgeInsets.fromLTRB(26, 18, 26, 18),
                    child: SizedBox(
                      width: double.infinity,
                      height: 104,
                      child: Column(children: [
                        Text('STATEMENT ${_i + 1} OF ${_q.statements.length}', style: T.typed.copyWith(fontSize: 12, color: const Color(0xFF8A6B45))),
                        Expanded(
                          child: Center(
                            child: Text(
                              '“${_s.text}”',
                              textAlign: TextAlign.center,
                              style: T.typed.copyWith(fontSize: 18, color: broken ? C.crimson : null, decoration: broken ? TextDecoration.lineThrough : null, decorationColor: C.crimson, decorationThickness: 2),
                            ),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  IconPress('arrow_left', label: 'Previous statement', onTap: () => _move(-1)),
                  Expanded(
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      for (var k = 0; k < _q.statements.length; k++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: k == _i ? 24 : 10,
                          height: 10,
                          decoration: BoxDecoration(color: _broken.contains(k) ? C.crimson : k == _i ? C.gold : const Color(0x77F8EBCF), borderRadius: BorderRadius.circular(5)),
                        ),
                    ]),
                  ),
                  IconPress('arrow_right', label: 'Next statement', onTap: () => _move(1)),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: GameButton('Press', icon: 'chat', tone: Tone.dark, wide: true, onTap: _press)),
                  const SizedBox(width: 10),
                  Expanded(child: GameButton('Show clue', icon: 'accuse', tone: Tone.red, wide: true, onTap: _show)),
                ]),
              ]),
            ),
          ),
        ),
      ),
    ]);
  }
}

/// White flash, breaking mask and a red stamp.
class LieStamp extends StatelessWidget {
  const LieStamp({super.key});
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Stack(fit: StackFit.expand, children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 1, end: 0),
            duration: const Duration(milliseconds: 420),
            builder: (_, v, _) => ColoredBox(color: Colors.white.withValues(alpha: v)),
          ),
          const ColoredBox(color: Color(0x7705070F)),
          const Align(alignment: Alignment(0, -.42), child: Sprite('fx/lie_mask', height: 240, loop: false, alignment: Alignment.center)),
          Align(
            alignment: const Alignment(0, .1),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeInCubic,
              builder: (_, v, child) => Opacity(opacity: v, child: Transform.rotate(angle: -.16, child: Transform.scale(scale: 3 - 2 * v, child: child))),
              child: const Stack(alignment: Alignment.center, children: [
                Pic('ui/stamp_round', width: 230, height: 236),
                GameText('LIE!', size: 112, color: Color(0xFFFF4B4F), outline: C.cream, width: 14),
              ]),
            ),
          ),
        ]),
      );
}

class _Cracked extends StatelessWidget {
  const _Cracked({required this.who, required this.clean});
  final String who;
  final bool clean;
  @override
  Widget build(BuildContext context) => Panel(
        title: 'Lie busted!',
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (Art.anims.containsKey('anim/${who}_act')) Sprite('anim/${who}_act', height: 220) else ClipRect(child: Character(who, mood: 'caught', height: 220)),
          const SizedBox(height: 6),
          Text('${cast[who]!.name} cracked!', textAlign: TextAlign.center, style: T.heading.copyWith(fontSize: 26)),
          const SizedBox(height: 10),
          Stars(clean ? 1 : 0, 1, pop: true, size: 54),
          Text(clean ? 'Not one wrong clue.' : 'No wrong clues next time for the star.', textAlign: TextAlign.center, style: T.small),
          const SizedBox(height: 16),
          GameButton('Continue', wide: true, onTap: () => Navigator.pop(context)),
        ]),
      );
}

/// Used by the accusation: the picture of one chosen clue.
class ClueChip extends StatelessWidget {
  const ClueChip(this.id, {super.key});
  final String? id;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 68,
        height: 68,
        child: SkinBox('item_slot', scale: .24, padding: const EdgeInsets.all(11), child: Center(child: id == null ? const GameText('?', size: 32, color: C.goldLight) : Pic(clueBook[id]!.image))),
      );
}
