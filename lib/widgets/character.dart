import 'package:flutter/material.dart';
import '../core/assets.dart';
import 'ui.dart';

/// Waist-up character. Breathes, talks and nods while [talking], and bounces when the mood changes.
class Character extends StatefulWidget {
  const Character(this.who, {super.key, this.mood = 'neutral', this.talking = false, this.height = 420, this.flip = false});
  final String who, mood;
  final bool talking, flip;
  final double height;
  @override
  State<Character> createState() => _CharacterState();
}

class _CharacterState extends State<Character> with TickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))..repeat(reverse: true);
  late final AnimationController _pop = AnimationController(vsync: this, duration: const Duration(milliseconds: 520), value: 1);
  late final AnimationController _nod = AnimationController(vsync: this, duration: const Duration(milliseconds: 210));

  static const _moods = ['neutral', 'talk', 'fake_smile', 'angry', 'shocked', 'sad', 'smug', 'caught'];

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cache();
  }

  void _cache() {
    for (final m in _moods) {
      precacheImage(AssetImage(Art.path('characters/${widget.who}/$m')), context, onError: (_, _) {});
    }
  }

  @override
  void didUpdateWidget(Character old) {
    super.didUpdateWidget(old);
    if (old.who != widget.who) _cache();
    if (old.mood != widget.mood || old.who != widget.who) _pop.forward(from: 0);
    if (old.talking != widget.talking) _sync();
  }

  void _sync() {
    if (widget.talking) {
      _nod.repeat(reverse: true);
    } else {
      _nod.animateBack(0, duration: const Duration(milliseconds: 160));
    }
  }

  @override
  void dispose() {
    _nod.dispose();
    _breath.dispose();
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The calm face opens its mouth while the text is running, then closes it.
    final mood = widget.mood == 'neutral' && widget.talking ? 'talk' : widget.mood;
    return AnimatedBuilder(
      animation: Listenable.merge([_breath, _pop, _nod]),
      builder: (_, child) {
        final b = Curves.easeInOut.transform(_breath.value);
        final p = Curves.elasticOut.transform(_pop.value);
        final nod = Curves.easeInOut.transform(_nod.value) * .011;
        return Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values((widget.flip ? -1 : 1) * (1 + (1 - p) * .05), 1 + b * .012 + nod - (1 - p) * .06, 1),
          child: child,
        );
      },
      child: SizedBox(
        height: widget.height,
        child: OverflowBox(
          minWidth: 0,
          minHeight: 0,
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          alignment: Alignment.bottomCenter,
          // Every face of one person is drawn at the same scale, so keep that scale instead of fitting each picture.
          child: Image.asset(Art.path('characters/${widget.who}/$mood'), scale: 760 / widget.height, gaplessPlayback: true, excludeFromSemantics: true, errorBuilder: (_, _, _) => const SizedBox()),
        ),
      ),
    );
  }
}

/// Head and shoulders in the golden oval frame.
class Portrait extends StatelessWidget {
  const Portrait(this.who, this.mood, {super.key, this.height = 112, this.talking = false});
  final String who, mood;
  final double height;
  final bool talking;
  static const _headTop = {'rose': .17, 'grubb': .145, 'pemberton': .016, 'bea': .09};
  @override
  Widget build(BuildContext context) {
    final width = height * 334 / 384, face = height * 1.5;
    return SizedBox(
      width: width,
      height: height,
      child: Stack(children: [
        Positioned.fill(child: Pic('ui/frame_portrait', fit: BoxFit.fill, width: width, height: height)),
        // The dark oval inside the frame.
        Positioned(
          left: width * .185,
          right: width * .185,
          top: height * .135,
          bottom: height * .175,
          child: ClipOval(
            child: OverflowBox(
              maxHeight: double.infinity,
              maxWidth: double.infinity,
              alignment: Alignment.topCenter,
              // Shorter people sit lower in the picture, so lift them to keep every face in the oval.
              child: Transform.translate(offset: Offset(0, height * .02 - face * (_headTop[who] ?? .06)), child: SizedBox(width: face * 1.3, height: face, child: Character(who, mood: mood, talking: talking, height: face))),
            ),
          ),
        ),
      ]),
    );
  }
}
