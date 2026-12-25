import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

import '../content/cast.dart';
import '../core/game_state.dart';
import '../core/models.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import 'character.dart';
import 'skin.dart';
import 'ui.dart';

/// Plays [lines] one by one. Tap once to finish the text, tap again for the next line.
/// [stage] draws what is behind the box and knows who is speaking.
class DialoguePlayer extends StatefulWidget {
  const DialoguePlayer({super.key, required this.lines, required this.onDone, required this.stage, this.portrait = false, this.onSkip});
  final List<Line> lines;
  final VoidCallback onDone;
  final Widget Function(BuildContext context, Line line, bool talking) stage;
  final bool portrait;
  final VoidCallback? onSkip;
  @override
  State<DialoguePlayer> createState() => _DialoguePlayerState();
}

class _DialoguePlayerState extends State<DialoguePlayer> with TickerProviderStateMixin {
  late final AnimationController _type = AnimationController(vsync: this);
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 620), value: 1);
  int _i = 0;
  bool _done = false;
  Line get _line => widget.lines[_i];

  @override
  void initState() {
    super.initState();
    _type.addListener(_voice);
    _type.addStatusListener((s) => s == AnimationStatus.completed && mounted ? setState(() {}) : null);
    _start();
  }

  static const _voices = {'chet': 'low', 'pemberton': 'low', 'grubb': 'low', 'boone': 'low', 'marsh': 'low', 'rose': 'high', 'vivian': 'high', 'dolly': 'high', 'duke': 'low'};
  int _spoken = 0;
  bool _aloud = false;

  /// With voices off: a tiny blip every few letters, lower or higher for each person.
  void _voice() {
    final who = _line.who;
    if (who == null || _aloud || !_type.isAnimating) return;
    final at = (_line.text.length * _type.value).floor() ~/ 4;
    if (at == _spoken) return;
    _spoken = at;
    final i = (at * 4).clamp(0, _line.text.length - 1);
    if (RegExp('[A-Za-z]').hasMatch(_line.text[i])) Sound.play('blip_${_voices[who] ?? 'mid'}', volume: .3);
  }

  /// Sounds the story needs the player to hear.
  void _cue() {
    final t = _line.text, sfx = _line.sfx;
    if (sfx != null) {
      unawaited(Sound.play(sfx));
      if (const {'crash', 'stamp', 'sting'}.contains(sfx)) {
        _shake.forward(from: 0);
        Game.read(context).thud();
      }
      return;
    }
    if (t.contains('Hm-hm-HMM?')) return unawaited(Sound.play('hum_up'));
    if (t.contains('Hm-hm-hmm.')) return unawaited(Sound.play(_line.who == 'dolly' ? 'hum_down' : 'hum_down_low'));
    if (_line.who == null && t.startsWith('CRUNCH')) return unawaited(Sound.play('crunch'));
    if (_line.who == null && _line.mood == 'biscuit') return unawaited(Sound.play('bark', volume: .7));
    if (_line.mood == 'caught') unawaited(Sound.play('wrong', volume: .5));
  }

  void _start() {
    _spoken = 0;
    _cue();
    // Words appear at the speed of the voice.
    final voice = Sound.say(_line.text, _line.who);
    _aloud = voice != null;
    _type.duration = Duration(milliseconds: voice == null ? 220 + _line.text.length * 26 : (voice * 900).round());
    _type.forward(from: 0);
  }

  void _tap() {
    if (_done) return;
    if (_type.isAnimating) {
      _type.value = 1;
      setState(() {});
      return;
    }
    Game.read(context).tick();
    if (_i + 1 < widget.lines.length) {
      setState(() => _i++);
      _start();
    } else {
      _done = true;
      widget.onDone();
    }
  }

  @override
  void dispose() {
    Sound.hush(_line.text);
    _type.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final line = _line;
    final talking = _type.isAnimating && line.who != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _shake,
            builder: (_, child) {
              final k = 1 - _shake.value;
              return Transform.translate(offset: Offset(sin(_shake.value * 46) * 13 * k, cos(_shake.value * 38) * 9 * k), child: child);
            },
            child: widget.stage(context, line, talking),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 340,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x0005070F), Color(0xE605070F)]),
                ),
              ),
            ),
          ),
          Positioned(
            left: 8,
            right: 8,
            bottom: MediaQuery.paddingOf(context).bottom + 10,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SpeechBox(line: line, type: _type, portrait: widget.portrait, talking: talking),
              ),
            ),
          ),
          if (widget.onSkip != null)
            Positioned(
              right: 12,
              top: MediaQuery.paddingOf(context).top + 8,
              child: Press(
                label: 'Skip',
                onTap: () {
                  if (_done) return;
                  _done = true;
                  widget.onSkip!();
                },
                child: const Padding(padding: EdgeInsets.symmetric(vertical: 4), child: Plate('Skip', size: 17, height: 38)),
              ),
            ),
        ],
      ),
    );
  }
}

class SpeechBox extends StatelessWidget {
  const SpeechBox({super.key, required this.line, required this.type, this.portrait = false, this.talking = false});
  final Line line;
  final Animation<double> type;
  final bool portrait, talking;

  @override
  Widget build(BuildContext context) {
    final person = cast[line.who];
    final face = portrait && person != null;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 142, minWidth: double.infinity),
            child: SkinBox(
              'dialog_box',
              scale: .58,
              padding: EdgeInsets.fromLTRB(
                40,
                face
                    ? 52
                    : person == null
                    ? 42
                    : 46,
                38,
                44,
              ),
              child: AnimatedBuilder(
                animation: type,
                builder: (_, _) {
                  final shown = (line.text.length * type.value).ceil().clamp(0, line.text.length);
                  // The hidden part stays in place so that words never jump to the next line.
                  return Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: line.text.substring(0, shown)),
                        TextSpan(
                          text: line.text.substring(shown),
                          style: const TextStyle(color: Colors.transparent),
                        ),
                      ],
                    ),
                    semanticsLabel: line.text,
                    textAlign: person == null ? TextAlign.center : TextAlign.start,
                    style: person == null ? T.body.copyWith(fontFamily: 'Playfair', fontStyle: FontStyle.italic, color: const Color(0xFF6B3A22), fontSize: 18) : T.body.copyWith(fontSize: 18, color: C.woodDark),
                  );
                },
              ),
            ),
          ),
        ),
        if (person != null) Positioned(left: face ? 104 : 22, top: 4, child: Plate(person.name)),
        if (face) Positioned(left: 6, top: -50, child: Portrait(line.who!, line.mood, talking: talking)),
        Positioned(
          right: 34,
          bottom: 26,
          child: AnimatedBuilder(
            animation: type,
            builder: (_, _) => AnimatedOpacity(opacity: type.isCompleted ? 1 : 0, duration: const Duration(milliseconds: 200), child: const _Bouncer()),
          ),
        ),
      ],
    );
  }
}

class _Bouncer extends StatefulWidget {
  const _Bouncer();
  @override
  State<_Bouncer> createState() => _BouncerState();
}

class _BouncerState extends State<_Bouncer> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(milliseconds: 620))..repeat(reverse: true);
  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (_, child) => Transform.translate(offset: Offset(0, 4 * _t.value), child: child),
    child: Transform.rotate(angle: 1.5708, child: const Pic('ui/arrow_right', width: 24, height: 20)),
  );
}
