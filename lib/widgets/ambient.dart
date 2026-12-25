import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../core/assets.dart';
import '../core/models.dart';
import '../core/sound.dart';
import 'sprite.dart';
import 'ui.dart';

/// Warm dust floating in lamplight.
class Dust extends StatefulWidget {
  const Dust({super.key, this.count = 26, this.color = const Color(0xFFFFE2A0)});
  final int count;
  final Color color;
  @override
  State<Dust> createState() => _DustState();
}

class _DustState extends State<Dust> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(seconds: 40))..repeat();
  late final List<_Mote> _motes = [for (var i = 0; i < widget.count; i++) _Mote(Random(i * 7 + 3))];
  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(child: RepaintBoundary(child: CustomPaint(painter: _DustPainter(_t, _motes, widget.color), size: Size.infinite)));
}

class _Mote {
  _Mote(Random r) : x = r.nextDouble(), y = r.nextDouble(), size = .7 + r.nextDouble() * 1.9, speed = (1 + r.nextInt(3)).toDouble(), phase = r.nextDouble() * 6.28;
  final double x, y, size, speed, phase;
}

class _DustPainter extends CustomPainter {
  _DustPainter(this.t, this.motes, this.color) : super(repaint: t);
  final Animation<double> t;
  final List<_Mote> motes;
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint();
    for (final m in motes) {
      final a = t.value * 6.28318 * m.speed + m.phase;
      final y = (m.y - t.value * m.speed) % 1.0;
      paint.color = color.withValues(alpha: (.18 + .34 * (sin(a * 3) + 1) / 2) * sin(y * pi).clamp(0, 1));
      canvas.drawCircle(Offset((m.x + sin(a) * .02) * s.width, y * s.height), m.size, paint);
    }
  }

  @override
  bool shouldRepaint(_DustPainter old) => false;
}

/// Falling rain plus a lightning flash now and then.
class Storm extends StatefulWidget {
  const Storm({super.key});
  @override
  State<Storm> createState() => _StormState();
}

class _StormState extends State<Storm> with TickerProviderStateMixin {
  late final AnimationController _rain = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  late final AnimationController _flash = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));
  final _random = Random();
  Timer? _next;
  double _x = .5;
  int _strike = 0;

  @override
  void initState() {
    super.initState();
    _plan(first: true);
  }

  void _plan({bool first = false}) {
    _next = Timer(Duration(milliseconds: first ? 900 : 4200 + _random.nextInt(5200)), () {
      if (!mounted) return;
      setState(() {
        _x = .1 + _random.nextDouble() * .7;
        _strike++;
      });
      _flash.forward(from: 0);
      Sound.play('thunder', volume: .45 + _random.nextDouble() * .3);
      _plan();
    });
  }

  @override
  void dispose() {
    _next?.cancel();
    _rain.dispose();
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: LayoutBuilder(
          builder: (_, box) => Stack(children: [
            // The bottom of the bolt is a ground splash, so it stays hidden while the bolt is in the sky.
            if (_strike > 0) Positioned(left: box.maxWidth * _x - 70, top: -10, child: ClipRect(child: Align(alignment: Alignment.topCenter, heightFactor: .8, child: Sprite('fx/lightning', key: ValueKey(_strike), height: box.maxHeight * .36, width: 140, loop: false, alignment: Alignment.topCenter)))),
            Positioned.fill(
              child: FadeTransition(
                opacity: TweenSequence<double>([
                  TweenSequenceItem(tween: Tween(begin: 0, end: .42), weight: 12),
                  TweenSequenceItem(tween: Tween(begin: .42, end: .06), weight: 18),
                  TweenSequenceItem(tween: Tween(begin: .06, end: .26), weight: 12),
                  TweenSequenceItem(tween: Tween(begin: .26, end: 0), weight: 58),
                ]).animate(_flash),
                child: const ColoredBox(color: Color(0xFFCFE0FF)),
              ),
            ),
            Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _RainPainter(_rain)))),
          ]),
        ),
      );
}

class _RainPainter extends CustomPainter {
  _RainPainter(this.t) : super(repaint: t);
  final Animation<double> t;
  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < 70; i++) {
      final x = (i * 0.61803) % 1.0;
      final speed = 1 + (i % 3);
      final y = ((i * 0.37) % 1.0 + t.value * speed) % 1.0;
      final len = 12.0 + (i % 5) * 5;
      paint
        ..color = const Color(0xFFBFD6FF).withValues(alpha: .10 + (i % 4) * .05)
        ..strokeWidth = .8 + (i % 3) * .4;
      final p = Offset(x * (s.width + 60) - y * 40, y * (s.height + 40) - 20);
      canvas.drawLine(p, p + Offset(-len * .16, len), paint);
    }
  }

  @override
  bool shouldRepaint(_RainPainter old) => false;
}

/// Moves a small animated guest across its parent, waits, and does it again.
class VisitorView extends StatefulWidget {
  const VisitorView(this.v, this.size, {super.key});
  final Visitor v;
  final Size size;
  @override
  State<VisitorView> createState() => _VisitorViewState();
}

class _VisitorViewState extends State<VisitorView> with SingleTickerProviderStateMixin {
  late final AnimationController _go = AnimationController(vsync: this, duration: Duration(seconds: widget.v.seconds));
  Timer? _wait;
  bool _back = false;
  bool get _crosses => widget.v.from.$1 < 0 || widget.v.from.$1 > 1;

  @override
  void initState() {
    super.initState();
    _go.addStatusListener((s) {
      if (s != AnimationStatus.completed) return;
      if (_crosses) {
        setState(() {});
        _wait = Timer(Duration(seconds: widget.v.pause), _start);
      } else {
        _back = !_back;
        _go.forward(from: 0);
      }
    });
    _crosses ? _wait = Timer(Duration(seconds: 2 + widget.v.pause ~/ 3), _start) : _go.forward();
  }

  void _start() {
    if (!mounted) return;
    setState(() {});
    _go.forward(from: 0);
  }

  @override
  void dispose() {
    _wait?.cancel();
    _go.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.v, s = widget.size;
    final w = v.size * s.width;
    if (_crosses && !_go.isAnimating) return const SizedBox();
    return IgnorePointer(
      child: Stack(children: [
        AnimatedBuilder(
          animation: _go,
          builder: (_, child) {
            final t = _crosses ? _go.value : Curves.easeInOut.transform(_back ? 1 - _go.value : _go.value);
            final x = v.from.$1 + (v.to.$1 - v.from.$1) * t;
            final y = v.from.$2 + (v.to.$2 - v.from.$2) * t + sin(t * pi * 6) * v.wobble;
            return Positioned(left: x * s.width - w / 2, top: y * s.height - w, width: w, height: w, child: child!);
          },
          child: Sprite(v.anim, flip: v.to.$1 < v.from.$1, width: w, height: w),
        ),
      ]),
    );
  }
}

/// Slow camera drift over a full illustration.
class DriftArt extends StatefulWidget {
  const DriftArt(this.art, {super.key, this.dim = 0});
  final String art;
  final double dim;
  @override
  State<DriftArt> createState() => _DriftArtState();
}

class _DriftArtState extends State<DriftArt> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat(reverse: true);
  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
        child: Stack(fit: StackFit.expand, children: [
          AnimatedBuilder(
            animation: _t,
            builder: (_, child) {
              final e = Curves.easeInOut.transform(_t.value);
              return Transform.translate(offset: Offset((e - .5) * 14, (.5 - e) * 10), child: Transform.scale(scale: 1.06 + e * .06, child: child));
            },
            child: Pic(Art.scene(widget.art), fit: BoxFit.cover),
          ),
          if (widget.dim > 0) ColoredBox(color: const Color(0xFF05070F).withValues(alpha: widget.dim)),
        ]),
      );
}
