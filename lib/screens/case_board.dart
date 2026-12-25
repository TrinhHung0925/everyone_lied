import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../content/endings.dart';
import '../content/story.dart' show caseTwoAt, story;
import '../core/assets.dart';
import '../core/game_state.dart';
import '../core/models.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/sprite.dart';
import '../widgets/ui.dart';

/// Detective board with one photo per chapter, joined by red string. This is the level map of the game.
/// With [unlock] the string runs to that chapter and its lock breaks.
class CaseBoard extends StatefulWidget {
  const CaseBoard({super.key, this.unlock, required this.onOpen, required this.onHome});
  final int? unlock;
  final VoidCallback onOpen, onHome;
  @override
  State<CaseBoard> createState() => _CaseBoardState();
}

class _CaseBoardState extends State<CaseBoard> with TickerProviderStateMixin {
  static const _pitch = 194.0, _top = 100.0, _photoW = 152.0, _photoH = 164.0, _caseGap = 104.0;

  /// A build for trying things out can open case two at once: --dart-define=OPEN_ALL=true
  static const _openAll = bool.fromEnvironment('OPEN_ALL');

  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(milliseconds: 4200));
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  late final AnimationController _rattle = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  final ScrollController _scroll = ScrollController();
  int _asked = -1, _cue = 0;
  bool _ready = false;

  /// The newest chapter the player may open.
  late final int _now = widget.unlock ?? _newest(Game.read(context));
  static int _newest(GameState game) => max(game.furthest, _openAll || (game.furthest == caseTwoAt - 1 && game.endings.contains('end_true')) ? caseTwoAt : 0);

  /// Height of the pin of chapter [i]. Case two starts lower, under its own ribbon.
  static double _pinY(int i) => _top + i * _pitch + (i >= caseTwoAt ? _caseGap : 0);

  double _part(double from, double to) => ((_t.value - from) / (to - from)).clamp(0.0, 1.0);

  @override
  void initState() {
    super.initState();
    _t.addListener(() {
      const cues = [(.1, 'stamp'), (.24, 'page'), (.76, 'clue')];
      while (_cue < cues.length && _t.value >= cues[_cue].$1) {
        Sound.play(cues[_cue].$2);
        if (cues[_cue].$2 != 'page') Game.read(context).thud();
        _cue++;
      }
    });
    if (widget.unlock == null) {
      _cue = 3;
      _t.value = 1;
      _ready = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _show());
  }

  double _scrollTo(int i) => (_pinY(i) - _scroll.position.viewportDimension * .36).clamp(0.0, _scroll.position.maxScrollExtent);

  Future<void> _show() async {
    if (!mounted) return;
    if (widget.unlock == null) return _scroll.jumpTo(_scrollTo(_now));
    _scroll.jumpTo(_scrollTo(_now - 1));
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted || _ready) return;
    _t.forward().whenComplete(() => mounted ? setState(() => _ready = true) : null);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (mounted && !_ready) _scroll.animateTo(_scrollTo(_now), duration: const Duration(milliseconds: 1500), curve: Curves.easeInOut);
  }

  void _skip() {
    _cue = 3;
    _t.value = 1;
    _scroll.jumpTo(_scrollTo(_now));
    setState(() => _ready = true);
  }

  @override
  void dispose() {
    _t.dispose();
    _pulse.dispose();
    _rattle.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool _done(GameState game, int i) => i < _now || (_now == i && widget.unlock == null && game.endings.contains(i == story.length - 1 ? 'end_two' : i == caseTwoAt - 1 ? 'end_true' : ''));

  static (int, int) _stars(GameState game, Chapter c) {
    var lit = 0, total = 0;
    for (final b in c.beats) {
      if (b is SearchBeat) {
        total += 2;
        lit += ['all', 'nohint'].where((s) => game.stars.contains('${b.roomId}_$s')).length;
      } else if (b is QuestionBeat) {
        total++;
        if (game.stars.contains(b.id)) lit++;
      }
    }
    return (lit, total);
  }

  void _tapPhoto(GameState game, int i) {
    if (!_ready) return;
    if (i > _now) {
      game.tap('tick');
      setState(() => _asked = i);
      _rattle.forward(from: 0);
      return;
    }
    game.tap('page');
    // The open chapter goes on where the player left. Older ones start again.
    if (i != game.chapter) game.goTo(i, 0);
    widget.onOpen();
  }

  @override
  Widget build(BuildContext context) {
    final game = Game.of(context);
    final pad = MediaQuery.paddingOf(context);
    final open = widget.unlock ?? game.chapter;
    return Scaffold(
      backgroundColor: const Color(0xFF6E4326),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _ready ? null : _skip,
        child: Stack(fit: StackFit.expand, children: [
          SingleChildScrollView(
            controller: _scroll,
            physics: _ready ? null : const NeverScrollableScrollPhysics(),
            child: Stack(children: [
              const Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _CorkPainter()))),
              Padding(
                padding: EdgeInsets.only(top: pad.top, bottom: pad.bottom + 120),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(children: [
                      LayoutBuilder(builder: (_, box) => _photos(game, box.maxWidth)),
                      if (widget.unlock == null) ...[
                        const Ribbon('Endings', width: 260),
                        const SizedBox(height: 10),
                        Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 12, children: [for (final e in endingBook.values) _ending(e, game.endings.contains(e.id))]),
                      ],
                    ]),
                  ),
                ),
              ),
            ]),
          ),
          const IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(radius: 1.15, colors: [Color(0x00000000), Color(0x9912060A)], stops: [.55, 1])))),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: pad.top + 92,
            child: const IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xF02A1409), Color(0xD02A1409), Color(0x002A1409)], stops: [0, .6, 1])))),
          ),
          Positioned(
            top: pad.top + 6,
            left: 10,
            right: 10,
            child: Row(children: [
              IconPress('home', label: 'Main menu', onTap: widget.onHome),
              const Expanded(child: Center(child: Plate('Case board'))),
              const CoinPill(),
            ]),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: pad.bottom + 12,
            child: AnimatedSlide(
              offset: _ready ? Offset.zero : const Offset(0, 2),
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutBack,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: GameButton(widget.unlock == null ? 'Continue: Chapter ${open + 1}' : 'Open Chapter ${open + 1}', icon: 'magnifier', wide: true, onTap: _ready ? widget.onOpen : null),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _photos(GameState game, double w) {
    // Photos swing left and right. The pin is at the top of each photo.
    Offset pin(int i) => Offset(w * (i.isEven ? .27 : .73), _pinY(i));
    final pins = [for (var i = 0; i < story.length; i++) pin(i)];
    return SizedBox(
      width: w,
      height: _pinY(story.length - 1) + _pitch + 10,
      child: Stack(clipBehavior: Clip.none, children: [
        for (final (i, c) in story.indexed) ...[
          if (_note(game, c, i) case final note?)
            Positioned(
              left: i.isEven ? w * .27 + _photoW / 2 + 8 : 12,
              right: i.isEven ? 12 : w * .27 + _photoW / 2 + 8,
              top: pin(i).dy - 14,
              child: Transform.rotate(angle: i.isEven ? .025 : -.025, child: note),
            ),
          Positioned(left: pin(i).dx - _photoW / 2, top: pin(i).dy - 8, width: _photoW, height: _photoH, child: _photo(game, c, i)),
        ],
        Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _StringPainter(pins, _now, _t, _part)))),
        Positioned(left: 0, right: 0, top: _pinY(caseTwoAt) - 122, child: const Center(child: Ribbon('Case two', width: 250))),
        AnimatedBuilder(
          animation: _t,
          builder: (_, _) {
            final along = Curves.easeInOut.transform(_part(.22, .62)), home = Curves.easeInOut.transform(_part(.62, .74));
            final at = pin(_now), rest = Offset(at.dx + (_now.isEven ? 1 : -1) * (_photoW / 2 + 48), at.dy + 156);
            final from = _now > 0 ? _StringPainter.string(pin(_now - 1), at).computeMetrics().first : null;
            final p = from == null || along == 1 ? Offset.lerp(at, rest, from == null ? 1 : home)! : from.getTangentForOffset(from.length * along)!.position;
            final left = home < 1 ? at.dx < w / 2 : _now.isEven;
            final moving = _t.value > .22 && home < 1;
            return Positioned(
              left: p.dx - 42,
              top: p.dy - 78,
              child: IgnorePointer(child: Sprite(moving ? 'anim/nell_walk' : 'anim/nell_search', width: 84, height: 84, flip: left)),
            );
          },
        ),
      ]),
    );
  }

  /// Yellow note next to a photo. Far chapters have none, so they stay a mystery.
  Widget? _note(GameState game, Chapter c, int i) {
    final hint = switch (i) { const (caseTwoAt - 1) => ('FINAL CHAPTER', 'Somebody in this house did it.'), caseTwoAt => ('NEW CASE', 'There is a boat. There is a wedding. There is a problem.'), _ => null };
    if (i > _now + 1 && hint == null) return null;
    final (lit, total) = _stars(game, c);
    final open = i <= _now;
    final head = open ? 'CHAPTER ${c.number}' : i == _now + 1 ? 'UP NEXT' : hint!.$1;
    final text = i <= _now + 1 ? c.tease : hint!.$2;
    final note = DecoratedBox(
      decoration: BoxDecoration(
        color: open ? const Color(0xFFFFE492) : const Color(0xFFE9D3A2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: C.woodDark, width: 2),
        boxShadow: const [BoxShadow(color: Color(0x77000000), blurRadius: 5, offset: Offset(2, 4))],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9, 6, 9, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(head, style: T.typed.copyWith(fontSize: 12, height: 1.2, color: C.crimson)),
          Text(text, maxLines: 3, overflow: TextOverflow.ellipsis, style: T.hand.copyWith(fontSize: 17, height: 1)),
          if (open) Row(children: [const Pic('ui/star_full', width: 18, height: 18), const SizedBox(width: 4), Text('$lit/$total', style: T.typed.copyWith(fontSize: 14, height: 1.3))]),
        ]),
      ),
    );
    if (i != _now || widget.unlock == null) return note;
    return AnimatedBuilder(animation: _t, builder: (_, child) => Transform.scale(scale: Curves.easeOutBack.transform(_part(.82, 1)), child: child), child: note);
  }

  Widget _photo(GameState game, Chapter c, int i) {
    final near = i <= _now + 1;
    return Semantics(
      button: true,
      label: i <= _now ? 'Chapter ${c.number}, ${c.title}' : 'Chapter ${c.number}, locked',
      child: GestureDetector(
        onTap: () => _ready ? _tapPhoto(game, i) : _skip(),
        child: AnimatedBuilder(
          animation: Listenable.merge([_rattle, if (i == _now) _t, if (i == _now) _pulse, if (i == _now - 1) _t]),
          builder: (_, _) {
            final shake = i == _asked ? sin(_rattle.value * 6 * pi) * .06 * (1 - _rattle.value) : 0.0;
            // 0 is a dark locked photo, 1 is fully open.
            final lit = i < _now ? 1.0 : i > _now ? 0.0 : Curves.easeOut.transform(_part(.76, 1));
            final strain = i == _now ? _part(.64, .76) : 0.0;
            final stamp = i == _now - 1 && widget.unlock != null ? _part(.04, .1) : 1.0;
            return Transform.rotate(
              alignment: Alignment.topCenter,
              angle: (i.isEven ? -.045 : .04) + shake,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFF6EAD0),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: C.woodDark, width: 2.5),
                  boxShadow: [
                    const BoxShadow(color: Color(0x99000000), blurRadius: 8, offset: Offset(3, 6)),
                    if (i == _now && lit > 0) BoxShadow(color: C.goldLight.withValues(alpha: (.45 + .45 * _pulse.value) * lit), blurRadius: 20, spreadRadius: 4),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                  child: Column(children: [
                    Expanded(
                      child: ClipRect(
                        child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
                          const ColoredBox(color: Color(0xFF16202F)),
                          if (near)
                            lit == 1
                                ? _cover(c)
                                : ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: 5 * (1 - lit), sigmaY: 5 * (1 - lit), tileMode: TileMode.clamp), child: _cover(c)),
                          if (lit < 1) ColoredBox(color: const Color(0xFF0A1020).withValues(alpha: .62 * (1 - lit))),
                          if (!near) const Center(child: GameText('?', size: 78, color: Color(0xFF6D7FA8), outline: Color(0xFF0B1020))),
                          if (near && lit < 1)
                            Center(
                              child: Opacity(
                                opacity: 1 - lit,
                                child: Transform.translate(
                                  offset: Offset(0, -40 * lit),
                                  child: Transform.rotate(
                                    angle: strain < 1 ? sin(strain * 28) * .3 * strain : 0,
                                    child: Transform.scale(scale: 1 + strain * .3, child: Pic(strain == 1 ? 'ui/unlock' : 'ui/lock', width: 46, height: 46)),
                                  ),
                                ),
                              ),
                            ),
                          if (_done(game, i) && stamp > 0)
                            Center(child: Opacity(opacity: stamp, child: Transform.scale(scale: 2.4 - 1.4 * Curves.easeIn.transform(stamp), child: const _Cracked()))),
                        ]),
                      ),
                    ),
                    SizedBox(
                      height: 40,
                      child: Center(
                        child: Text(near ? c.title : 'Chapter ${c.number}', textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: T.hand.copyWith(fontSize: 19, height: .92)),
                      ),
                    ),
                  ]),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _cover(Chapter c) => Pic(Art.scene(c.cover), fit: BoxFit.cover, alignment: const Alignment(0, -.35), cacheWidth: 420);

  Widget _ending(Ending e, bool seen) => SizedBox(
        width: 104,
        child: Column(children: [
          Container(
            height: 150,
            width: 104,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: seen ? C.gold : const Color(0xFF4A4F66), width: 2.5), color: C.night),
            child: seen ? Pic(Art.scene('scenes/${e.id}'), fit: BoxFit.cover, cacheWidth: 320) : const Center(child: Pic('ui/lock', width: 40)),
          ),
          const SizedBox(height: 5),
          Text(seen ? e.title : '???', textAlign: TextAlign.center, maxLines: 2, style: T.small.copyWith(color: C.cream)),
        ]),
      );
}

/// Red rubber stamp on a solved chapter.
class _Cracked extends StatelessWidget {
  const _Cracked();
  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -.22,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 5, 8, 2),
          decoration: BoxDecoration(color: const Color(0xCCF8EBCF), borderRadius: BorderRadius.circular(5), border: Border.all(color: C.crimson, width: 3)),
          child: Text('CRACKED', style: T.typed.copyWith(fontSize: 19, height: 1.1, letterSpacing: 1.5, color: C.crimson)),
        ),
      );
}

class _StringPainter extends CustomPainter {
  _StringPainter(this.pins, this.now, this.t, this.part) : super(repaint: t);
  final List<Offset> pins;
  final int now;
  final Animation<double> t;
  final double Function(double, double) part;

  /// Hangs a little, like real string.
  static Path string(Offset a, Offset b) {
    final m = Offset.lerp(a, b, .5)! + const Offset(0, 22);
    return Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(m.dx, m.dy, b.dx, b.dy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    Paint line(double w, Color c) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w
      ..color = c;
    for (var i = 0; i + 1 < pins.length; i++) {
      final m = string(pins[i], pins[i + 1]).computeMetrics().first;
      final got = i + 1 < now ? 1.0 : i + 1 > now ? 0.0 : Curves.easeInOut.transform(part(.22, .62));
      // The way ahead is only pencil dashes.
      for (var d = m.length * got; d < m.length; d += 14) {
        canvas.drawPath(m.extractPath(d, min(d + 7, m.length)), line(2.4, const Color(0x99391B12)));
      }
      if (got == 0) continue;
      final p = m.extractPath(0, m.length * got);
      canvas.drawPath(p.shift(const Offset(2, 4)), line(3.4, const Color(0x66000000)));
      canvas.drawPath(p, line(4.4, const Color(0xFF5E0F16)));
      canvas.drawPath(p, line(2.6, const Color(0xFFE23B45)));
    }
    for (final (i, p) in pins.indexed) {
      final color = i <= now ? const Color(0xFFE23B45) : const Color(0xFF7D7F92);
      canvas.drawCircle(p + const Offset(2, 4), 8, Paint()..color = const Color(0x66000000));
      canvas.drawCircle(p, 8.5, Paint()..color = C.woodDark);
      canvas.drawCircle(p, 6.5, Paint()..color = color);
      canvas.drawCircle(p + const Offset(-2, -2), 2.1, Paint()..color = const Color(0xCCFFFFFF));
    }
  }

  @override
  bool shouldRepaint(_StringPainter old) => old.now != now || old.pins.first != pins.first;
}

/// Cork with crumbs, drawn once.
class _CorkPainter extends CustomPainter {
  const _CorkPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFB27A48));
    final r = Random(5);
    final n = (size.width * size.height / 420).round();
    for (final (color, width) in const [(Color(0x558A5429), 3.4), (Color(0x55DDA76C), 2.6), (Color(0x66623618), 1.8)]) {
      canvas.drawPoints(
        ui.PointMode.points,
        [for (var i = 0; i < n; i++) Offset(r.nextDouble() * size.width, r.nextDouble() * size.height)],
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_CorkPainter old) => false;
}
