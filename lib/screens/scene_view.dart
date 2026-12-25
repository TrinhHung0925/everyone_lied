import 'package:flutter/material.dart';
import '../core/assets.dart';
import '../core/models.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/ambient.dart';
import '../widgets/character.dart';
import '../widgets/dialogue.dart';
import '../widgets/sprite.dart';
import '../widgets/ui.dart';

/// The room behind a conversation, with the current speaker in front.
class RoomStage extends StatelessWidget {
  const RoomStage({super.key, required this.art, required this.who, this.mood = 'neutral', this.talking = false, this.storm = false, this.lift = 150});
  final String art, mood;
  final String? who;
  final bool talking, storm;
  final double lift;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, box) {
          final h = (box.maxHeight - lift) * .78;
          return Stack(fit: StackFit.expand, children: [
            DriftArt(art, dim: .38),
            const DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(center: Alignment(0, -.25), radius: .9, colors: [Color(0x33FFD98A), Color(0x0005070F), Color(0xAA05070F)], stops: [0, .5, 1]))),
            const Dust(count: 18),
            if (storm) const Storm(),
            Positioned(
              left: 0,
              right: 0,
              bottom: lift,
              height: h,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, a) {
                  final left = child.key == const ValueKey('nell');
                  return FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: Offset(left ? -.25 : .25, 0), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: child));
                },
                child: who == null ? const SizedBox(key: ValueKey('none')) : who == 'biscuit'
                        ? Align(key: const ValueKey('biscuit'), alignment: Alignment.bottomCenter, child: Sprite('anim/biscuit_suspicious', height: h * .62))
                        : Character(who!, key: ValueKey(who!), mood: mood, talking: talking, height: h, flip: who != 'nell'),
              ),
            ),
          ]);
        },
      );
}

class SceneView extends StatelessWidget {
  const SceneView(this.beat, {super.key, required this.onDone});
  final SceneBeat beat;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final art = Art.scene(beat.art), room = art.startsWith('rooms/');
    return DialoguePlayer(
        lines: beat.lines,
        onDone: onDone,
        onSkip: onDone,
        portrait: !room,
        stage: (_, line, talking) => room
            ? RoomStage(art: art, who: line.who ?? (line.mood == 'biscuit' ? 'biscuit' : null), mood: line.mood, talking: talking, storm: beat.storm)
            : Stack(fit: StackFit.expand, children: [DriftArt(art), const Dust(count: 14), if (beat.storm) const Storm()]),
      );
  }
}

/// Asks, then lets the other person answer before the story moves on.
class ChoiceScene extends StatefulWidget {
  const ChoiceScene(this.beat, {super.key, required this.onDone});
  final ChoiceBeat beat;
  final ValueChanged<Option> onDone;
  @override
  State<ChoiceScene> createState() => _ChoiceSceneState();
}

class _ChoiceSceneState extends State<ChoiceScene> {
  Option? _picked;

  @override
  Widget build(BuildContext context) {
    final b = widget.beat, o = _picked;
    if (o == null) {
      return ChoiceView(art: b.art, prompt: b.prompt, options: b.options, onPick: (o) => o.reply.isEmpty ? widget.onDone(o) : setState(() => _picked = o));
    }
    return DialoguePlayer(
      lines: o.reply,
      onDone: () => widget.onDone(o),
      stage: (_, line, talking) => RoomStage(art: b.art, who: line.who, mood: line.mood, talking: talking),
    );
  }
}

class ChoiceView extends StatefulWidget {
  const ChoiceView({super.key, required this.art, required this.prompt, required this.options, required this.onPick});
  final String art;
  final Line prompt;
  final List<Option> options;
  final ValueChanged<Option> onPick;
  @override
  State<ChoiceView> createState() => _ChoiceViewState();
}

class _ChoiceViewState extends State<ChoiceView> {
  Line get prompt => widget.prompt;

  @override
  void initState() {
    super.initState();
    Sound.say(prompt.text, prompt.who);
  }

  @override
  void dispose() {
    Sound.hush(prompt.text);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        RoomStage(art: widget.art, who: prompt.who, mood: prompt.mood, lift: 300),
        Positioned(
          left: 16,
          right: 16,
          bottom: MediaQuery.paddingOf(context).bottom + 16,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Panel(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(prompt.text, textAlign: TextAlign.center, style: T.heading.copyWith(fontSize: 20)),
                  const SizedBox(height: 14),
                  for (final o in widget.options)
                    GameButton(o.text, wide: true, tone: Tone.dark, onTap: () => widget.onPick(o)),
                ]),
              ),
            ),
          ),
        ),
      ]);
}
