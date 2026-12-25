import 'package:flutter/material.dart';
import '../core/assets.dart';

/// Plays a frame by frame animation, such as `anim/biscuit_walk`.
class Sprite extends StatefulWidget {
  const Sprite(this.id, {super.key, this.height, this.width, this.loop = true, this.flip = false, this.fps, this.onDone, this.alignment = Alignment.bottomCenter});
  final String id;
  final double? height, width;
  final bool loop, flip;
  final int? fps;
  final VoidCallback? onDone;
  final Alignment alignment;
  @override
  State<Sprite> createState() => _SpriteState();
}

class _SpriteState extends State<Sprite> with SingleTickerProviderStateMixin {
  late final AnimationController _time = AnimationController(vsync: this);
  List<ImageProvider> _frames = const [];
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _time.addStatusListener((s) {
      if (s == AnimationStatus.completed && !widget.loop) widget.onDone?.call();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_frames.isEmpty) _load();
  }

  @override
  void didUpdateWidget(Sprite old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id) _load();
  }

  Future<void> _load() async {
    final id = widget.id;
    final info = Art.anims[id];
    if (info == null) {
      // The art is missing: skip it so that the game never waits forever.
      if (!widget.loop) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? widget.onDone?.call() : null);
      return;
    }
    final (fps, count) = info;
    final frames = [for (var i = 1; i <= count; i++) AssetImage(Art.path('$id/${i.toString().padLeft(2, '0')}'))];
    await Future.wait([for (final f in frames) precacheImage(f, context, onError: (_, _) {})]);
    if (!mounted || widget.id != id) return;
    _time.duration = Duration(milliseconds: (1000 * count / (widget.fps ?? fps)).round());
    setState(() {
      _frames = frames;
      _ready = true;
    });
    widget.loop ? _time.repeat() : _time.forward(from: 0);
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return SizedBox(width: widget.width, height: widget.height);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _time,
        builder: (_, _) {
          final i = (_time.value * _frames.length).floor().clamp(0, _frames.length - 1);
          return Transform.flip(
            flipX: widget.flip,
            child: Image(image: _frames[i], width: widget.width, height: widget.height, fit: BoxFit.contain, alignment: widget.alignment, gaplessPlayback: true, excludeFromSemantics: true),
          );
        },
      ),
    );
  }
}
