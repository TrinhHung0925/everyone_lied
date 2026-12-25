import 'dart:math';
import 'package:flutter/material.dart';
import '../content/cast.dart';
import '../content/clues.dart';
import '../content/rooms.dart';
import '../content/story.dart' show story;
import '../core/game_state.dart';
import '../core/models.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/ambient.dart';
import '../widgets/sprite.dart';
import '../widgets/ui.dart';

enum _Mark { done, here, next, later }

/// Cutaway mansion. Searched rooms are lit, the lock of the new room breaks, and the rest wait in the dark.
class MapView extends StatefulWidget {
  const MapView({super.key, required this.room, required this.chapter, required this.beat, required this.onEnter, required this.onHome, required this.onNotebook});
  final Room room;
  final Chapter chapter;

  /// Place of this search in the chapter.
  final int beat;
  final VoidCallback onEnter, onHome, onNotebook;
  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> with TickerProviderStateMixin {
  static const _w = 941.0, _h = 1672.0;

  /// Every search of the whole story, in order: chapter number and room.
  static final List<(int, Room)> _stops = [for (final c in story) for (final b in c.beats) if (b is SearchBeat) (c.number, rooms[b.roomId]!)];

  late final AnimationController _walk = AnimationController(vsync: this);
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  late final AnimationController _unlock = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  late final AnimationController _rattle = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  late final Room _from;
  late final List<Offset> _path;
  late final int _here = _stops.indexWhere((s) => s.$2.id == widget.room.id);
  bool _there = false, _opening = false, _broken = false;
  Room? _asked;
  int _askedCount = 0;

  @override
  void initState() {
    super.initState();
    final last = rooms[Game.read(context).lastRoom];
    // The way in, when the last room is on another map: the first of these that is not the room itself.
    final gate = switch (widget.room.map) { 'ui/map_mansion' => ['02_dining_room'], 'ui/map_ship' => ['19_sun_deck', '20_bridal_suite'], _ => ['15_ballroom', '13_chapel'] };
    _from = last != null && last.map == widget.room.map ? last : rooms[gate.firstWhere((id) => id != widget.room.id, orElse: () => gate.first)]!;
    _path = _route(_from, widget.room);
    _walk.duration = Duration(milliseconds: (500 + _length * 2300).round());
    _unlock.addListener(() {
      if (_broken || _unlock.value < .45) return;
      setState(() => _broken = true);
      Sound.play('clue');
      Game.read(context).thud();
    });
    _arrive(again: last?.id == widget.room.id);
  }

  Future<void> _arrive({required bool again}) async {
    if (again) {
      // Back from the room: its lock is already gone.
      _broken = true;
      _unlock.value = 1;
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;
      await _unlock.forward().orCancel.catchError((_) {});
    }
    if (!mounted) return;
    await _walk.forward().orCancel.catchError((_) {});
    if (mounted) setState(() => _there = true);
  }

  @override
  void dispose() {
    _walk.dispose();
    _pulse.dispose();
    _unlock.dispose();
    _rattle.dispose();
    super.dispose();
  }

  static Offset _spot(Room r) => Offset(r.mapX, r.mapY);

  /// Rooms on one floor are joined by a corridor. Other floors go through the stairs in the middle of the house.
  /// Outside, the garden path joins the buildings and the ballroom is the way up the hill.
  static List<Offset> _route(Room a, Room b) {
    final from = _spot(a), to = _spot(b);
    if (a.id == b.id) return [from, to];
    if (a.map != 'ui/map_grounds') {
      const stairs = .505;
      if ((from.dy - to.dy).abs() < .06) return [from, to];
      return [from, Offset(stairs, from.dy), Offset(stairs, to.dy), to];
    }
    const hall = Offset(.5, .575);
    const gates = {
      '16_clock_tower': [Offset(.70, .42), Offset(.62, .43)],
      '17_pickle_factory': [Offset(.30, .375), Offset(.42, .41)],
      '13_chapel': [Offset(.475, .80), Offset(.485, .66)],
      '18_servants_passage': [Offset(.475, .80), Offset(.485, .66)],
      '14_crypt': [Offset(.475, .82), Offset(.485, .66)],
    };
    final out = gates[a.id] ?? const <Offset>[], into = (gates[b.id] ?? const <Offset>[]).reversed;
    final up = {'16_clock_tower', '17_pickle_factory'};
    final low = {'13_chapel', '18_servants_passage', '14_crypt'};
    if (low.contains(a.id) && low.contains(b.id)) return [from, out.first, into.last, to];
    final through = up.contains(a.id) != up.contains(b.id) && a.id != '15_ballroom' && b.id != '15_ballroom';
    return [from, ...out, if (through) hall, ...into, to];
  }

  double get _length => [for (var i = 1; i < _path.length; i++) (_path[i] - _path[i - 1]).distance].fold(0.0, (a, b) => a + b);

  /// Place on the route after [t] of the walk, and whether they face left.
  (Offset, bool) _along(double t) {
    var left = t * _length, flip = false;
    for (var i = 1; i < _path.length; i++) {
      final a = _path[i - 1], b = _path[i], d = (b - a).distance;
      if ((b.dx - a.dx).abs() > .01) flip = b.dx < a.dx;
      if (left <= d || i == _path.length - 1) return (d == 0 ? b : Offset.lerp(a, b, (left / d).clamp(0, 1))!, flip);
      left -= d;
    }
    return (_path.last, flip);
  }

  _Mark _mark(int i) => i < _here ? _Mark.done : i == _here ? _Mark.here : i == _here + 1 ? _Mark.next : _Mark.later;

  void _enter() {
    if (_opening || !_there) return;
    setState(() => _opening = true);
    Sound.play('door');
    Game.read(context).enterRoom(widget.room.id);
  }

  /// The player taps a room on the map.
  void _ask(int i) {
    if (_mark(i) == _Mark.here) return _enter();
    Game.read(context).tap(_mark(i) == _Mark.done ? 'tap' : 'tick');
    _rattle.forward(from: 0);
    final n = ++_askedCount;
    setState(() => _asked = _stops[i].$2);
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted && n == _askedCount) setState(() => _asked = null);
    });
  }

  String _answer(Room r) {
    final i = _stops.indexWhere((s) => s.$2.id == r.id);
    return switch (_mark(i)) {
      _Mark.done => 'Searched. Even the dust talked.',
      _Mark.next when _stops[i].$1 == widget.chapter.number => 'Up next. One crime scene at a time.',
      _ => 'Locked until Chapter ${_stops[i].$1}.',
    };
  }

  /// What waits after this room, so the player always sees the next step.
  String get _then {
    for (final b in widget.chapter.beats.skip(widget.beat + 1)) {
      switch (b) {
        case SearchBeat b:
          return 'Then: search ${rooms[b.roomId]!.name.replaceFirst('The ', 'the ')}';
        case QuestionBeat b:
          return 'Then: grill ${cast[b.who]!.name}';
        case AccuseBeat _:
          return 'Then: point the finger';
        default:
      }
    }
    return widget.chapter.number < story.length ? 'Then: Chapter ${widget.chapter.number + 1}, ${story[widget.chapter.number].title}' : 'Then: the truth';
  }

  @override
  Widget build(BuildContext context) {
    final game = Game.of(context);
    final pad = MediaQuery.paddingOf(context);
    // Rooms near the bottom would hide behind the board, so it hangs from the top for them.
    final low = widget.room.mapY > .56;
    return Stack(fit: StackFit.expand, children: [
      LayoutBuilder(builder: (_, box) {
        // Fit the whole house on screen, with the soft edge of the picture hidden behind it.
        final w = min(box.maxWidth, box.maxHeight * _w / _h), h = w * _h / _w, k = w / _w;
        return Stack(children: [
          Positioned.fill(child: ColorFiltered(colorFilter: const ColorFilter.mode(Color(0xBB05070F), BlendMode.srcOver), child: Transform.scale(scale: 1.35, child: Pic(widget.room.map, fit: BoxFit.cover)))),
          Positioned(left: (box.maxWidth - w) / 2, top: max(0.0, (box.maxHeight - h) / 2), width: w, height: h, child: _house(game, w, h, k)),
          const Positioned.fill(child: Dust(count: 16)),
        ]);
      }),
      Positioned(
        top: pad.top + 6,
        left: 10,
        right: 10,
        child: Column(children: [
          Row(children: [
            IconPress('home', label: 'Main menu', onTap: widget.onHome),
            Expanded(child: Center(child: Plate('Chapter ${widget.chapter.number}'))),
            IconPress('notebook', label: 'Notebook', onTap: widget.onNotebook, badge: '${clueOrder(game.chapter).where(game.clues.contains).length}'),
          ]),
          const SizedBox(height: 2),
          _Track(widget.chapter, widget.beat, _pulse),
        ]),
      ),
      Positioned(
        left: 16,
        right: 16,
        top: low ? pad.top + 96 : null,
        bottom: low ? null : pad.bottom + 10,
        child: AnimatedSlide(
          offset: _there ? Offset.zero : Offset(0, low ? -1.8 : 1.6),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutBack,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Panel(
                title: widget.room.name,
                padding: const EdgeInsets.fromLTRB(28, 66, 28, 20),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(widget.room.hook, textAlign: TextAlign.center, style: T.hand.copyWith(color: C.goldLight, fontSize: 22)),
                  const SizedBox(height: 6),
                  GameButton('Search the room', icon: 'magnifier', wide: true, onTap: _there ? _enter : null),
                  Text(_then, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.small.copyWith(color: C.creamDark)),
                ]),
              ),
            ),
          ),
        ),
      ),
      if (_opening)
        Positioned.fill(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 260),
            builder: (_, v, child) => Opacity(opacity: v, child: child),
            child: ColoredBox(
              color: C.ink,
              child: Center(child: Sprite('fx/door_open', height: 380, loop: false, onDone: widget.onEnter)),
            ),
          ),
        ),
    ]);
  }

  /// The house picture with everything that stands on it. [k] turns picture pixels into screen points.
  Widget _house(GameState game, double w, double h, double k) {
    final here = <(int, Room)>[for (final (i, s) in _stops.indexed) if (s.$2.map == widget.room.map) (i, s.$2)];
    Rect area(Room r) => Rect.fromLTRB(r.area.left * k, r.area.top * k, r.area.right * k, r.area.bottom * k);
    // The triangle under the roof is wide only at the bottom.
    Offset middle(Room r) => r.peak ? Offset(area(r).center.dx, area(r).top + area(r).height * .62) : area(r).center;
    final asked = _asked;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: Pic(widget.room.map, fit: BoxFit.fill)),
      Positioned.fill(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _FogPainter([for (final (i, r) in here) (area(r), r.peak, _mark(i))], _pulse, _unlock),
          ),
        ),
      ),
      Positioned.fill(child: CustomPaint(painter: _TrailPainter([for (final p in _path) Offset(p.dx * w, p.dy * h)], _walk))),
      for (final (i, r) in here) _sign(game, i, r, middle(r), area(r)),
      AnimatedBuilder(
        animation: _walk,
        builder: (_, _) {
          final (spot, flip) = _along(Curves.easeInOut.transform(_walk.value));
          final p = Offset(spot.dx * w, spot.dy * h);
          final size = w * .22;
          return IgnorePointer(
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: p.dx - size / 2, top: p.dy - size * .62, child: Sprite(_there ? 'anim/nell_search' : 'anim/nell_walk', width: size, height: size, flip: flip)),
              Positioned(left: p.dx + (flip ? size * .28 : -size * .72), top: p.dy - size * .06, child: Sprite(_there ? 'anim/biscuit_sniff' : 'anim/biscuit_walk', width: size * .46, height: size * .44, flip: flip)),
            ]),
          );
        },
      ),
      if (asked != null)
        Positioned(
          left: (middle(asked).dx - 88).clamp(4.0, max(4.0, w - 180)),
          top: max(0.0, middle(asked).dy - 84),
          width: 176,
          child: IgnorePointer(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(_askedCount),
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              builder: (_, v, child) => Transform.scale(scale: v, alignment: Alignment.bottomCenter, child: child),
              child: Paper(padding: const EdgeInsets.fromLTRB(16, 13, 16, 15), child: Text(_answer(asked), textAlign: TextAlign.center, style: T.hand.copyWith(fontSize: 19))),
            ),
          ),
        ),
    ]);
  }

  /// Stars on a searched room, a lock on a closed one, and the lock that breaks right now.
  Widget _sign(GameState game, int i, Room r, Offset mid, Rect area) {
    final mark = _mark(i);
    final lock = mark == _Mark.later ? 26.0 : 42.0;
    final Widget child = switch (mark) {
      _Mark.done => Align(
          alignment: Alignment.bottomCenter,
          child: FittedBox(fit: BoxFit.scaleDown, child: Stars([for (final s in ['all', 'nohint']) if (game.stars.contains('${r.id}_$s')) s].length, 2, size: 22)),
        ),
      _Mark.here => AnimatedBuilder(
          animation: _unlock,
          builder: (_, _) {
            final v = _unlock.value, up = ((v - .55) / .45).clamp(0.0, 1.0);
            if (v == 1) return const SizedBox.expand();
            return OverflowBox(
              maxWidth: 160,
              maxHeight: 160,
              child: Stack(alignment: Alignment.center, children: [
                if (_broken) const Sprite('fx/smoke_poof', width: 130, height: 130, loop: false, alignment: Alignment.center),
                Opacity(
                  opacity: 1 - up,
                  child: Transform.translate(
                    offset: Offset(0, -46 * Curves.easeOut.transform(up)),
                    child: Transform.rotate(
                      angle: _broken ? 0 : sin(v * 60) * .28 * (v / .45),
                      child: Transform.scale(scale: _broken ? 1.25 : 1 + v * .4, child: Pic(_broken ? 'ui/unlock' : 'ui/lock', width: 50, height: 50)),
                    ),
                  ),
                ),
              ]),
            );
          },
        ),
      _ => AnimatedBuilder(
          animation: _rattle,
          builder: (_, child) => Transform.rotate(angle: _asked?.id == r.id ? sin(_rattle.value * 6 * pi) * .3 * (1 - _rattle.value) : 0, child: child),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Opacity(opacity: mark == _Mark.next ? 1 : .75, child: Pic('ui/lock', width: lock, height: lock)),
                if (mark == _Mark.next) const GameText('NEXT', size: 17, color: C.goldLight, width: 4),
              ]),
            ),
          ),
        ),
    };
    // Small rooms still get a target that a thumb can hit.
    final box = Rect.fromCenter(center: mark == _Mark.done ? area.center : mid, width: max(48, area.width), height: mark == _Mark.done ? max(48, area.height) : max(48, area.height * .7));
    return Positioned.fromRect(
      rect: box,
      child: Semantics(
        button: true,
        label: switch (mark) { _Mark.done => '${r.name}, searched', _Mark.here => '${r.name}, search now', _Mark.next => 'Next room, locked', _Mark.later => 'Locked room' },
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => _ask(i), child: child),
      ),
    );
  }
}

/// Darkness over closed rooms, a warm frame on searched ones and a bright frame where to go now.
class _FogPainter extends CustomPainter {
  _FogPainter(this.areas, this.pulse, this.unlock) : super(repaint: Listenable.merge([pulse, unlock]));
  final List<(Rect, bool, _Mark)> areas;
  final Animation<double> pulse, unlock;

  static Path _shape(Rect r, bool peak) => peak
      ? (Path()
        ..moveTo(r.center.dx, r.top)
        ..lineTo(r.right, r.bottom)
        ..lineTo(r.left, r.bottom)
        ..close())
      : (Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(7))));

  @override
  void paint(Canvas canvas, Size size) {
    final lift = Curves.easeOut.transform(((unlock.value - .45) / .55).clamp(0, 1));
    void line(Path p, double width, Color color, [double blur = 0]) => canvas.drawPath(
          p,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..strokeJoin = StrokeJoin.round
            ..color = color
            ..maskFilter = blur > 0 ? MaskFilter.blur(BlurStyle.normal, blur) : null,
        );
    for (final (r, peak, mark) in areas) {
      final p = _shape(r, peak);
      final dark = switch (mark) { _Mark.done => 0.0, _Mark.here => .62 * (1 - lift), _Mark.next => .62, _Mark.later => .8 };
      if (dark > 0) canvas.drawPath(p, Paint()..color = const Color(0xFF060A18).withValues(alpha: dark));
      switch (mark) {
        case _Mark.done:
          line(p, 2, C.gold.withValues(alpha: .7));
        case _Mark.here:
          line(p, 9, C.goldLight.withValues(alpha: (.35 + .5 * pulse.value) * lift), 6);
          line(p, 3.2, C.goldLight.withValues(alpha: .35 + .65 * lift));
          // One flash when the lock breaks.
          if (lift > 0 && lift < 1) canvas.drawPath(p, Paint()..color = C.goldLight.withValues(alpha: .55 * (1 - lift)));
        case _Mark.next:
          line(p, 2.4, C.gold.withValues(alpha: .35 + .4 * pulse.value));
        case _Mark.later:
      }
    }
  }

  @override
  bool shouldRepaint(_FogPainter old) => true;
}

/// Golden crumbs to the new room. Nell and Biscuit pick them up as they walk.
class _TrailPainter extends CustomPainter {
  _TrailPainter(this.points, this.walk) : super(repaint: walk);
  final List<Offset> points;
  final Animation<double> walk;
  @override
  void paint(Canvas canvas, Size size) {
    if (walk.value == 1) return;
    final path = Path()..addPolygon(points, false);
    final passed = Curves.easeInOut.transform(walk.value);
    for (final m in path.computeMetrics()) {
      for (var d = m.length * passed + 12; d < m.length; d += 13) {
        final p = m.getTangentForOffset(d)!.position;
        canvas.drawCircle(p, 4.6, Paint()..color = C.woodDark);
        canvas.drawCircle(p, 3.1, Paint()..color = C.goldLight);
      }
    }
  }

  @override
  bool shouldRepaint(_TrailPainter old) => false;
}

/// The steps of this chapter in a row: rooms, liars, and the lock of the next chapter at the end.
class _Track extends StatelessWidget {
  const _Track(this.chapter, this.beat, this.pulse);
  final Chapter chapter;
  final int beat;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    final steps = [for (final (i, b) in chapter.beats.indexed) if (b is SearchBeat || b is QuestionBeat || b is AccuseBeat) (i, b)];
    final done = steps.where((s) => s.$1 < beat).length;
    return Semantics(
      label: 'Step ${done + 1} of ${steps.length} in this chapter',
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(color: const Color(0xCC141D35), borderRadius: BorderRadius.circular(18), border: Border.all(color: C.goldDark, width: 1.5)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (final (i, b) in steps) ...[
            _dot(i < beat, i == beat, switch (b) { SearchBeat _ => 'magnifier', AccuseBeat _ => 'accuse', _ => 'lie' }),
            Container(width: 14, height: 3, color: i < beat ? C.gold : const Color(0xFF4A5478)),
          ],
          Opacity(opacity: .85, child: Pic(chapter.number < story.length ? 'ui/lock' : 'ui/truth', width: 20, height: 20)),
        ]),
      ),
    );
  }

  Widget _dot(bool done, bool now, String icon) => AnimatedBuilder(
        animation: pulse,
        builder: (_, child) => Transform.scale(scale: now ? 1.02 + .14 * pulse.value : 1, child: child),
        child: Container(
          width: 28,
          height: 28,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: now ? C.crimson : done ? const Color(0xFF2B3F2F) : const Color(0xFF1B2442),
            border: Border.all(color: now ? C.goldLight : done ? C.gold : const Color(0xFF4A5478), width: 2),
          ),
          child: Opacity(opacity: done || now ? 1 : .55, child: Pic(done ? 'ui/check' : 'ui/$icon')),
        ),
      );
}
