import 'dart:math';
import 'package:flutter/material.dart';
import '../content/cast.dart';
import '../content/story.dart' show accuseQuestions, counterAttack, epilogue, firstAnswer, renoLines, returnLines, ticketLine, truthLines;
import '../core/game_state.dart';
import '../core/models.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/ambient.dart';
import '../widgets/character.dart';
import '../widgets/dialogue.dart';
import '../widgets/ui.dart';
import 'notebook.dart';
import 'question_view.dart';
import 'scene_view.dart';

enum _Step { choose, prove, counter, truth, comeback, reno, after }

/// Name the killer, prove it, then survive the counter attack.
class AccuseView extends StatefulWidget {
  const AccuseView({super.key, required this.onEnding});
  final ValueChanged<String> onEnding;
  @override
  State<AccuseView> createState() => _AccuseViewState();
}

class _AccuseViewState extends State<AccuseView> {
  static const _hall = 'rooms/01_library';
  _Step _step = _Step.choose;
  late final List<Line> _truth = truthLines(Game.read(context).choices);
  final _proof = List<String?>.filled(accuseQuestions.length, null);

  Future<void> _choose(String id) async {
    final yes = await showCard<bool>(
      context,
      (c) => Panel(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ClipRect(child: Character(id, mood: 'caught', height: 220)),
          const SizedBox(height: 10),
          Text('Accuse ${cast[id]!.name}?', textAlign: TextAlign.center, style: T.heading.copyWith(fontSize: 26)),
          Text(cast[id]!.role, style: T.small.copyWith(fontSize: 15)),
          const SizedBox(height: 16),
          GameButton('It was you!', wide: true, tone: Tone.red, icon: 'accuse', onTap: () => Navigator.pop(c, true)),
          GameButton('Not yet', wide: true, tone: Tone.dark, onTap: () => Navigator.pop(c, false)),
        ]),
      ),
    );
    if (yes != true || !mounted) return;
    Game.read(context).thud();
    Sound.play('stamp');
    if (id == 'grubb') return setState(() => _step = _Step.prove);
    widget.onEnding(switch (id) { 'pemberton' => 'end_butler', 'duke' => 'end_duke', _ => 'end_wrong_vivian' });
  }

  Future<void> _pick(int i) async {
    final id = await pickClue(context, title: accuseQuestions[i].$1, action: 'This proves it');
    if (id != null && mounted) setState(() => _proof[i] = id);
  }

  void _submit() {
    Game.read(context).thud();
    Sound.play('stamp');
    final ok = [for (var i = 0; i < _proof.length; i++) accuseQuestions[i].$2.contains(_proof[i])].every((e) => e);
    ok ? setState(() => _step = _Step.counter) : widget.onEnding('end_grubb_wins');
  }

  @override
  Widget build(BuildContext context) => switch (_step) {
        _Step.choose => _suspects(context),
        _Step.prove => _prove(context),
        _Step.counter => _Counter(onPick: (o) {
            Game.read(context).choose('final', o);
            o == 'truth' ? setState(() => _step = _Step.truth) : widget.onEnding('end_nell_lied');
          }),
        _Step.truth => DialoguePlayer(
            key: const ValueKey('truth'),
            lines: _truth,
            onDone: () {
              Sound.play('win');
              Sound.music('warm');
              setState(() => _step = _Step.comeback);
            },
            stage: (_, l, t) => RoomStage(art: _hall, who: l.who ?? (l.mood == 'biscuit' ? 'biscuit' : null), mood: l.mood, talking: t, storm: true),
          ),
        _Step.comeback => DialoguePlayer(
            key: const ValueKey('comeback'),
            lines: returnLines,
            portrait: true,
            onDone: () => setState(() => _step = _Step.reno),
            stage: (_, _, _) => const Stack(fit: StackFit.expand, children: [DriftArt('scenes/ch6_4_return'), Dust()]),
          ),
        _Step.reno => DialoguePlayer(
            key: const ValueKey('reno'),
            lines: renoLines,
            portrait: true,
            onDone: () => setState(() => _step = _Step.after),
            stage: (_, _, _) => const Stack(fit: StackFit.expand, children: [DriftArt('scenes/reno'), Dust()]),
          ),
        _Step.after => DialoguePlayer(
            key: const ValueKey('after'),
            lines: epilogue,
            portrait: true,
            onDone: () => widget.onEnding('end_true'),
            onSkip: () => widget.onEnding('end_true'),
            stage: (_, _, _) => const Stack(fit: StackFit.expand, children: [DriftArt('scenes/end_true'), Dust()]),
          ),
      };

  Widget _suspects(BuildContext context) => Stack(fit: StackFit.expand, children: [
        const DriftArt(_hall, dim: .62),
        const Dust(count: 16),
        SafeArea(
          child: Column(children: [
            const SizedBox(height: 6),
            const Ribbon('Who poisoned Rose?', width: 330),
            Text('Choose carefully. They are all liars.', style: T.small.copyWith(color: C.goldLight, fontSize: 15)),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  // Rows of three, four and three, so all ten faces fit on one screen.
                  child: LayoutBuilder(
                    builder: (_, box) {
                      final w = min((box.maxWidth - 20) / 4, (box.maxHeight / 3 - 44) * 334 / 384);
                      return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        for (final (from, to) in const [(0, 3), (3, 7), (7, 10)])
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              for (var i = from; i < to; i++) SizedBox(width: w, height: w * 384 / 334 + 32, child: _suspect(suspects[i], i)),
                            ]),
                          ),
                      ]);
                    },
                  ),
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.only(bottom: 12), child: GameButton('Check notebook', icon: 'notebook', tone: Tone.dark, onTap: () => openNotebook(context))),
          ]),
        ),
      ]);

  Widget _suspect(String id, int i) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 320 + i * 70),
        curve: Curves.easeOutBack,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: Press(
          label: 'Accuse ${cast[id]!.name}',
          onTap: () => _choose(id),
          child: LayoutBuilder(
            builder: (_, box) {
              final h = min(box.maxHeight - 32, box.maxWidth * 384 / 334);
              return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Portrait(id, 'neutral', height: h),
                SizedBox(height: 30, width: box.maxWidth, child: Center(child: Plate(cast[id]!.name, size: 15, height: 30))),
              ]);
            },
          ),
        ),
      );

  Widget _prove(BuildContext context) => Stack(fit: StackFit.expand, children: [
        const RoomStage(art: _hall, who: 'grubb', mood: 'smug', lift: 460),
        Positioned(
          left: 12,
          right: 12,
          bottom: MediaQuery.paddingOf(context).bottom + 12,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Panel(
                title: 'Prove it!',
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  for (var i = 0; i < _proof.length; i++)
                    Press(
                      label: accuseQuestions[i].$1,
                      onTap: () => _pick(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(children: [
                          ClueChip(_proof[i]),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(accuseQuestions[i].$1, style: T.body),
                              Text(_proof[i] == null ? 'Tap to choose a clue' : 'Tap to change', style: T.small),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                  const SizedBox(height: 8),
                  GameButton('Take him down', wide: true, tone: Tone.red, icon: 'accuse', onTap: _proof.contains(null) ? null : _submit),
                ]),
              ),
            ),
          ),
        ),
      ]);
}

class _Counter extends StatefulWidget {
  const _Counter({required this.onPick});
  final ValueChanged<String> onPick;
  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  bool _choice = false;
  @override
  Widget build(BuildContext context) => _choice
      ? ChoiceView(
          art: _AccuseViewState._hall,
          prompt: const Line('biscuit', 'Biscuit is looking right at you. Just like on the first night.'),
          options: const [Option('truth', 'He\'s right. I lied.'), Option('deny', 'That ticket is fake!')],
          onPick: (o) => widget.onPick(o.id),
        )
      : DialoguePlayer(
          lines: [
            ...counterAttack,
            Line('grubb', firstAnswer(Game.read(context).choices['nell_lie']), 'smug'),
            ticketLine,
            const Line('nell', '...', 'caught'),
          ],
          onDone: () => setState(() => _choice = true),
          stage: (context, l, t) => Stack(fit: StackFit.expand, children: [
            RoomStage(art: _AccuseViewState._hall, who: l.who, mood: l.mood, talking: t, storm: true),
            if (l == ticketLine)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 24,
                left: 0,
                right: 0,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeOutBack,
                  builder: (_, v, child) => Transform.rotate(angle: -.12 * v, child: Transform.scale(scale: v, child: child)),
                  child: const Pic('clues/bus_ticket', height: 150),
                ),
              ),
          ]),
        );
}
