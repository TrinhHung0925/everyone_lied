import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../content/clues.dart';
import '../content/rooms.dart';
import '../core/assets.dart';
import '../core/game_state.dart';
import '../core/models.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/ambient.dart';
import '../widgets/skin.dart';
import '../widgets/sprite.dart';
import '../widgets/ui.dart';

/// Hidden object room. Pinch to zoom, drag to look around, tap what is on the list.
class SearchView extends StatefulWidget {
  const SearchView(this.room, {super.key, required this.onDone, required this.onLeave});
  final Room room;
  final VoidCallback onDone, onLeave;
  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> with TickerProviderStateMixin {
  static const _listSize = 8;
  static const _artRatio = 941 / 1672;
  final _camera = TransformationController();
  late final AnimationController _glide = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  late final Map<String, Spot> _spots = Art.spots[widget.room.id] ?? const {};
  late final List<String> _list = _pickList();
  late final Map<String, GlobalKey> _slots = {for (final id in _list) id: GlobalKey()};
  final _stage = GlobalKey();
  final _found = <String>{}, _landed = <String>{};
  final _flying = <_Flight>[];
  final _misses = <DateTime>[];
  final _puffs = <_Puff>[];
  Size _child = Size.zero, _view = Size.zero;
  int _hints = 0, _id = 0;
  String? _hinted;
  bool _blocked = false, _finished = false;
  String? _bark;
  Timer? _barkTimer, _hintTimer;

  List<String> _pickList() {
    final clues = widget.room.clues.where(_spots.containsKey).toList();
    final others = _spots.keys.where((k) => !clues.contains(k)).toList()..shuffle();
    return ([...clues, ...others.take(max(0, _listSize - clues.length))])..shuffle();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && Game.read(context).stars.isEmpty) _say('Find everything on the list. Pinch to zoom in!', dog: true, ms: 4200);
    });
  }

  @override
  void dispose() {
    _barkTimer?.cancel();
    _hintTimer?.cancel();
    _glide.dispose();
    _camera.dispose();
    super.dispose();
  }

  void _layout(Size view) {
    if (view == _view) return;
    _view = view;
    // Cover the space, so there is never an empty edge.
    final w = max(view.width, view.height * _artRatio);
    final first = _child == Size.zero;
    _child = Size(w, w / _artRatio);
    // After the first layout the viewer is listening, so wait until this frame is done.
    first ? _camera.value = _home : WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _camera.value = _home : null);
  }

  Matrix4 get _home => Matrix4.translationValues((_view.width - _child.width) / 2, (_view.height - _child.height) * .45, 0);

  Rect _rectOf(String id) {
    final s = _spots[id]!;
    final (w, h) = Art.sizes[Art.item(widget.room.id, id)] ?? (1, 1);
    final k = s.size * _child.width / max(w, h);
    return Rect.fromLTWH(s.x * _child.width - w * k / 2, s.y * _child.height - h * k, w * k, h * k);
  }

  void _tap(Offset p) {
    if (_finished || _blocked) return;
    final zoom = _camera.value.getMaxScaleOnAxis();
    String? best;
    var bestD = double.infinity;
    for (final id in _spots.keys) {
      if (_found.contains(id)) continue;
      final r = _rectOf(id);
      final reach = max(r.longestSide / 2, 25 / zoom);
      final d = (p - r.center).distance;
      if (d > reach) continue;
      // Things on the list win over other things nearby.
      final score = d + (_list.contains(id) ? 0 : 1000);
      if (score < bestD) {
        bestD = score;
        best = id;
      }
    }
    if (best != null && _list.contains(best)) return _find(best);
    if (best != null) return _say('Nice ${itemName(best).toLowerCase()}. Not on the list.');
    _miss(p);
  }

  void _miss(Offset p) {
    Game.read(context).tick();
    final now = DateTime.now();
    _misses
      ..removeWhere((t) => now.difference(t).inMilliseconds > 3000)
      ..add(now);
    setState(() => _puffs.add(_Puff(_id++, p)));
    if (_misses.length >= 5) {
      _misses.clear();
      setState(() => _blocked = true);
      _say('Woof! Slow down. Look with your eyes!', dog: true, ms: 2000);
      Timer(const Duration(seconds: 2), () => mounted ? setState(() => _blocked = false) : null);
    }
  }

  void _say(String text, {bool dog = false, int ms = 1700}) {
    if (dog) Sound.play('bark');
    _barkTimer?.cancel();
    setState(() => _bark = dog ? '!$text' : text);
    _barkTimer = Timer(Duration(milliseconds: ms), () => mounted ? setState(() => _bark = null) : null);
  }

  void _find(String id) {
    final game = Game.read(context);
    game.thud();
    Sound.play('find');
    final r = _rectOf(id);
    final zoom = _camera.value.getMaxScaleOnAxis();
    final from = Rect.fromCenter(center: MatrixUtils.transformPoint(_camera.value, r.center), width: r.width * zoom, height: r.height * zoom);
    final stage = _stage.currentContext!.findRenderObject()! as RenderBox;
    final slot = _slots[id]!.currentContext!.findRenderObject()! as RenderBox;
    final to = stage.globalToLocal(slot.localToGlobal(slot.size.center(Offset.zero)));
    setState(() {
      _found.add(id);
      if (_hinted == id) _hinted = null;
      _flying.add(_Flight(id, from, to));
    });
  }

  Future<void> _land(_Flight f) async {
    setState(() {
      _flying.remove(f);
      _landed.add(f.id);
    });
    final game = Game.read(context);
    final clue = widget.room.clues.contains(f.id) ? clueBook[f.id] : null;
    if (clue != null && !game.clues.contains(f.id)) {
      game.addClue(f.id);
      Sound.play('clue');
      await showCard<void>(context, (c) => ClueCard(clue, fresh: true));
      if (!mounted) return;
    }
    if (_landed.length == _list.length && !_finished) _finish();
  }

  void _finish() {
    _finished = true;
    Sound.play('win');
    final game = Game.read(context);
    final before = {'${widget.room.id}_all', '${widget.room.id}_nohint'}.difference(game.stars).length;
    final firstTime = !game.stars.contains('${widget.room.id}_all');
    game.addStar('${widget.room.id}_all');
    if (_hints == 0) game.addStar('${widget.room.id}_nohint');
    final coins = firstTime ? Prices.roomReward : (before > 0 ? 10 : 5);
    game.earn(coins);
    showCard<void>(context, (c) => RoomDone(room: widget.room, stars: _hints == 0 ? 2 : 1, coins: coins), dismissible: false).then((_) => mounted ? widget.onDone() : null);
  }

  void _hint() {
    if (_hinted != null || _finished) return;
    final left = _list.where((id) => !_found.contains(id)).toList();
    if (left.isEmpty) return;
    if (_hints > 0 && !Game.read(context).spend(Prices.hint)) return _say('Not enough coins. Biscuit works for snacks, not for free.');
    _hints++;
    // Clues first: they move the story.
    left.sort((a, b) => (widget.room.clues.contains(b) ? 1 : 0) - (widget.room.clues.contains(a) ? 1 : 0));
    final from = _camera.value.clone();
    final move = Matrix4Tween(begin: from, end: _focusOn(left.first)).animate(CurvedAnimation(parent: _glide, curve: Curves.easeInOutCubic));
    void step() => _camera.value = move.value;
    move.addListener(step);
    _glide.forward(from: 0).whenComplete(() => move.removeListener(step));
    Sound.play('bark');
    setState(() => _hinted = left.first);
    _hintTimer?.cancel();
    _hintTimer = Timer(const Duration(seconds: 6), () => mounted ? setState(() => _hinted = null) : null);
  }

  /// The home view, moved only as far as needed to show the item.
  Matrix4 _focusOn(String id) {
    final c = _rectOf(id).center;
    final x = (_view.width / 2 - c.dx).clamp(_view.width - _child.width, 0.0);
    final y = (_view.height * .45 - c.dy).clamp(_view.height - _child.height, 0.0);
    return Matrix4.translationValues(x, y, 0);
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: C.ink,
      child: Stack(key: _stage, children: [
        Column(children: [
          Expanded(
            child: LayoutBuilder(builder: (_, box) {
              _layout(box.biggest);
              return Stack(children: [
                InteractiveViewer(
                  transformationController: _camera,
                  constrained: false,
                  minScale: 1,
                  maxScale: 3,
                  child: GestureDetector(
                    onTapUp: (d) => _tap(d.localPosition),
                    child: SizedBox.fromSize(size: _child, child: _roomArt()),
                  ),
                ),
                const Positioned(left: 0, right: 0, top: 0, height: 130, child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xCC05070F), Color(0x0005070F)]))))),
                if (_hinted != null) _hintDog(),
              ]);
            }),
          ),
          _tray(),
        ]),
        Positioned(
          top: top + 6,
          left: 10,
          right: 10,
          child: Row(children: [
            IconPress('home', label: 'Leave room', onTap: widget.onLeave),
            const SizedBox(width: 8),
            Expanded(child: Center(child: Plate(widget.room.name))),
            const SizedBox(width: 8),
            const CoinPill(),
          ]),
        ),
        for (final f in _flying) _FlightView(f, widget.room.id, key: ValueKey('fly_${f.id}'), onLand: () => _land(f)),
        if (_bark != null) _speech(top),
      ]),
    );
  }

  Widget _roomArt() => Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: Pic('rooms/${widget.room.id}', fit: BoxFit.cover)),
        for (final id in _spots.keys)
          if (!_found.contains(id)) _itemView(id),
        for (final v in widget.room.visitors) Positioned.fill(child: VisitorView(v, _child)),
        const Positioned.fill(child: Dust()),
        if (_hinted != null)
          Positioned.fromRect(
            rect: Rect.fromCircle(center: _rectOf(_hinted!).center, radius: 52),
            child: IgnorePointer(child: Sprite('fx/clue_found', key: ValueKey('ring_$_hinted'), width: 104, height: 104, alignment: Alignment.center)),
          ),
        for (final p in _puffs)
          Positioned(
            key: ValueKey(p.id),
            left: p.at.dx - 28,
            top: p.at.dy - 28,
            child: IgnorePointer(child: Sprite('fx/smoke_poof', width: 56, height: 56, loop: false, alignment: Alignment.center, onDone: () => mounted ? setState(() => _puffs.remove(p)) : null)),
          ),
      ]);

  Widget _itemView(String id) {
    final r = _rectOf(id);
    return Positioned.fromRect(
      rect: r,
      child: IgnorePointer(
        child: Transform.rotate(
          angle: _spots[id]!.angle * pi / 180,
          // A little darker than the drawing, so it sits in the lamplight like the furniture.
          child: ColorFiltered(colorFilter: const ColorFilter.mode(Color(0xFFCFC6C8), BlendMode.modulate), child: Pic(Art.item(widget.room.id, id))),
        ),
      ),
    );
  }

  Widget _hintDog() {
    final x = MatrixUtils.transformPoint(_focusOn(_hinted!), _rectOf(_hinted!).center).dx.clamp(70.0, max(70.0, _view.width - 70)).toDouble();
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      height: 120,
      child: IgnorePointer(child: _HintDog(key: ValueKey('dog_$_hinted'), x: x)),
    );
  }

  Widget _speech(double top) {
    final dog = _bark!.startsWith('!');
    return Positioned(
      top: top + 66,
      left: 30,
      right: 30,
      child: IgnorePointer(
        child: Center(
          child: Paper(
            padding: const EdgeInsets.fromLTRB(26, 16, 26, 18),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (dog) const Padding(padding: EdgeInsets.only(right: 8), child: Sprite('anim/biscuit_bark', height: 48, width: 54)),
              Flexible(child: Text(dog ? _bark!.substring(1) : _bark!, textAlign: TextAlign.center, style: T.hand.copyWith(fontSize: 21))),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _tray() => Container(
        padding: EdgeInsets.fromLTRB(8, 10, 8, MediaQuery.paddingOf(context).bottom + 6),
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [C.wood, C.woodDark]),
          border: Border(top: BorderSide(color: C.gold, width: 3)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(
            child: Column(children: [
              for (var row = 0; row < 2; row++)
                Row(children: [
                  for (var i = row * 4; i < row * 4 + 4; i++) Expanded(child: i < _list.length ? _slot(_list[i]) : const SizedBox()),
                ]),
            ]),
          ),
          const SizedBox(width: 6),
          Column(mainAxisSize: MainAxisSize.min, children: [
            IconPress('hint_paw', label: 'Ask Biscuit for a hint', size: 54, badge: _hints == 0 ? 'FREE' : '${Prices.hint}', onTap: _hint),
            const SizedBox(height: 7),
            Text('${_landed.length}/${_list.length}', style: T.heading.copyWith(color: C.goldLight, fontSize: 18)),
          ]),
        ]),
      );

  Widget _slot(String id) {
    final got = _landed.contains(id);
    return Semantics(
      label: '${itemName(id)}${got ? ', found' : ''}',
      child: SizedBox(
        height: 78,
        child: Column(children: [
          Expanded(
            child: AspectRatio(
              key: _slots[id],
              aspectRatio: 1,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                switchInCurve: Curves.easeOutBack,
                transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                child: got
                    ? const Pic('ui/item_slot_found', key: ValueKey('got'), fit: BoxFit.fill, width: 90, height: 90)
                    : SkinBox('item_slot', key: const ValueKey('want'), scale: .2, padding: const EdgeInsets.all(8), child: SizedBox.expand(child: Pic(Art.item(widget.room.id, id), cacheWidth: 160))),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 1, 2, 3),
            child: FittedBox(fit: BoxFit.scaleDown, child: ExcludeSemantics(child: Text(itemName(id), style: T.small.copyWith(color: got ? const Color(0xFF9BE39A) : C.cream, fontSize: 13, decoration: got ? TextDecoration.lineThrough : null)))),
          ),
        ]),
      ),
    );
  }
}

class _Puff {
  _Puff(this.id, this.at);
  final int id;
  final Offset at;
}

class _Flight {
  _Flight(this.id, this.from, this.to);
  final String id;
  final Rect from;
  final Offset to;
}

/// The found item grows, shines, then flies into its slot.
class _FlightView extends StatefulWidget {
  const _FlightView(this.f, this.room, {super.key, required this.onLand});
  final _Flight f;
  final String room;
  final VoidCallback onLand;
  @override
  State<_FlightView> createState() => _FlightViewState();
}

class _FlightViewState extends State<_FlightView> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(milliseconds: 980))..forward().whenComplete(() => mounted ? widget.onLand() : null);
  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _t,
        builder: (_, child) {
          final f = widget.f;
          final grow = Curves.easeOutBack.transform((_t.value / .4).clamp(0, 1));
          final fly = Curves.easeInCubic.transform(((_t.value - .48) / .52).clamp(0, 1));
          final start = f.from.center;
          final mid = Offset((start.dx + f.to.dx) / 2, min(start.dy, f.to.dy) - 70);
          final c = Offset.lerp(Offset.lerp(start, mid, fly), Offset.lerp(mid, f.to, fly), fly)!;
          final base = f.from.longestSide;
          final big = base + (max(base * 1.5, 92) - base) * grow;
          final size = big + (38 - big) * fly;
          return Positioned(
            left: c.dx - size / 2,
            top: c.dy - size / 2,
            width: size,
            height: size,
            child: IgnorePointer(
              child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                if (fly == 0) Positioned(left: -size * .4, right: -size * .4, top: -size * .4, bottom: -size * .4, child: child!),
                Pic(Art.item(widget.room, f.id), width: size, height: size),
              ]),
            ),
          );
        },
        child: const Sprite('fx/sparkle', loop: false, alignment: Alignment.center),
      );
}

/// Biscuit gallops in and barks below the hidden thing.
class _HintDog extends StatefulWidget {
  const _HintDog({super.key, required this.x});
  final double x;
  @override
  State<_HintDog> createState() => _HintDogState();
}

class _HintDogState extends State<_HintDog> {
  bool _there = false, _go = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? setState(() => _go = true) : null);
  }

  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
        AnimatedPositioned(
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeOut,
          left: _go ? widget.x - 60 : -140,
          bottom: 4,
          onEnd: () => mounted ? setState(() => _there = true) : null,
          child: Sprite(_there ? 'anim/biscuit_bark' : 'anim/biscuit_run', width: 120, height: 104),
        ),
      ]);
}

/// Big picture of a clue with Nell's handwritten note.
class ClueCard extends StatelessWidget {
  const ClueCard(this.clue, {super.key, this.fresh = false, this.action, this.onAction});
  final Clue clue;
  final bool fresh;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (fresh) const Ribbon('New clue!', width: 300),
          Paper(
            angle: -.012,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                height: 230,
                child: Stack(alignment: Alignment.center, children: [
                  if (fresh) const Positioned.fill(child: Sprite('fx/clue_found', loop: false, alignment: Alignment.center)),
                  Pic(clue.image, height: 200),
                ]),
              ),
              Text(clue.title, textAlign: TextAlign.center, style: T.heading.copyWith(color: C.woodDark, fontSize: 24)),
              const SizedBox(height: 8),
              Text(clue.note, textAlign: TextAlign.center, style: T.hand),
            ]),
          ),
          const SizedBox(height: 18),
          GameButton(action ?? (fresh ? 'Into the notebook' : 'Close'), tone: action == null ? Tone.gold : Tone.red, onTap: () {
            Navigator.pop(context);
            onAction?.call();
          }),
        ]),
      );
}

class RoomDone extends StatelessWidget {
  const RoomDone({super.key, required this.room, required this.stars, required this.coins});
  final Room room;
  final int stars, coins;
  @override
  Widget build(BuildContext context) => Panel(
        title: 'Room cleared!',
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Sprite('anim/biscuit_dance', height: 150),
          Text(room.name, textAlign: TextAlign.center, style: T.heading),
          const SizedBox(height: 12),
          Stars(stars, 2, pop: true),
          const SizedBox(height: 6),
          Text(stars == 2 ? 'No hints. Biscuit is impressed.' : 'Finish without hints for the second star.', textAlign: TextAlign.center, style: T.small),
          const SizedBox(height: 12),
          Row(mainAxisSize: MainAxisSize.min, children: [const Pic('ui/coin', width: 32, height: 32), const SizedBox(width: 8), Text('+$coins', style: T.heading.copyWith(color: C.goldLight))]),
          const SizedBox(height: 16),
          GameButton('Continue', wide: true, onTap: () => Navigator.pop(context)),
        ]),
      );
}
