import 'package:flutter/material.dart';
import '../core/assets.dart';
import '../core/game_state.dart';
import '../core/theme.dart';
import 'skin.dart';

/// A picture from the asset folder. Shows nothing if it is missing.
class Pic extends StatelessWidget {
  const Pic(this.id, {super.key, this.width, this.height, this.fit = BoxFit.contain, this.alignment = Alignment.center, this.cacheWidth});
  final String id;
  final double? width, height;
  final BoxFit fit;
  final Alignment alignment;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) => Image.asset(
        Art.path(id),
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        cacheWidth: cacheWidth,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => SizedBox(width: width, height: height),
      );
}

/// Shrinks a little while pressed, so every control feels solid.
class Press extends StatefulWidget {
  const Press({super.key, required this.child, required this.onTap, this.label, this.sound = 'tap'});
  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  final String sound;
  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> {
  bool _down = false;
  void _set(bool v) => mounted ? setState(() => _down = v) : null;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: widget.onTap != null,
        label: widget.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: widget.onTap == null ? null : (_) => _set(true),
          onTapCancel: () => _set(false),
          onTapUp: (_) => _set(false),
          onTap: widget.onTap == null
              ? null
              : () {
                  Game.read(context).tap(widget.sound);
                  widget.onTap!();
                },
          child: AnimatedScale(scale: _down ? .94 : 1, duration: const Duration(milliseconds: 90), curve: Curves.easeOut, child: widget.child),
        ),
      );
}

enum Tone { gold, green, red, dark }

/// Thick outlined lettering, so words read well on top of any art.
class GameText extends StatelessWidget {
  const GameText(this.text, {super.key, this.size = 22, this.color = Colors.white, this.outline = C.woodDark, this.width = 4, this.align = TextAlign.center, this.maxLines, this.font = 'Lilita'});
  final String text, font;
  final double size, width;
  final Color color, outline;
  final TextAlign align;
  final int? maxLines;
  @override
  Widget build(BuildContext context) {
    final base = T.button.copyWith(fontFamily: font, fontSize: size, color: color);
    final over = maxLines == null ? null : TextOverflow.ellipsis;
    return Stack(children: [
      ExcludeSemantics(
        child: Text(
          text,
          textAlign: align,
          maxLines: maxLines,
          overflow: over,
          style: TextStyle(fontFamily: font, fontSize: size, height: base.height, letterSpacing: base.letterSpacing, foreground: Paint()..style = PaintingStyle.stroke ..strokeWidth = width ..strokeJoin = StrokeJoin.round ..color = outline),
        ),
      ),
      Text(text, textAlign: align, maxLines: maxLines, overflow: over, style: base),
    ]);
  }
}

class GameButton extends StatelessWidget {
  const GameButton(this.text, {super.key, required this.onTap, this.tone = Tone.gold, this.icon, this.wide = false, this.small = false});
  final String text;
  final VoidCallback? onTap;
  final Tone tone;
  final String? icon;
  final bool wide, small;

  @override
  Widget build(BuildContext context) {
    final skin = switch (onTap == null ? null : tone) { Tone.gold => 'btn_gold', Tone.green => 'btn_green', Tone.red => 'btn_red', Tone.dark => 'btn_blue', null => 'btn_grey' };
    final long = text.length > (icon == null ? 24 : 20);
    final height = (small ? 66.0 : 80.0) + (long ? 12 : 0);
    final art = small ? 22.0 : 30.0;
    return Press(
      onTap: onTap,
      label: text,
      sound: 'click',
      child: SizedBox(
        height: height,
        width: wide ? double.infinity : null,
        child: SkinBox(
          skin,
          // The jewel on top makes the pill sit a little below the middle.
          padding: EdgeInsets.fromLTRB(height * .3, height * .2, height * .3, height * .1),
          child: Row(
            mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Pic('ui/$icon', width: art, height: art), const SizedBox(width: 8)],
              Flexible(
                child: ExcludeSemantics(
                  child: long ? GameText(text, size: small ? 15 : 17, maxLines: 2, width: 3.4) : FittedBox(fit: BoxFit.scaleDown, child: GameText(text, size: small ? 17 : 22, maxLines: 1, width: small ? 3.4 : 4)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Red ribbon with a title. Usually sits on the top edge of a panel.
class Ribbon extends StatelessWidget {
  const Ribbon(this.text, {super.key, this.width = 290});
  final String text;
  final double width;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: width * .39,
        child: Stack(alignment: Alignment.center, children: [
          Pic('ui/banner', width: width, height: width * .39, fit: BoxFit.fill),
          // The ribbon curves up in the middle.
          Align(alignment: const Alignment(0, -.32), child: SizedBox(width: width * .7, child: FittedBox(fit: BoxFit.scaleDown, child: GameText(text, size: 25, color: C.goldLight)))),
        ]),
      );
}

/// Brass plate with engraved words.
class Plate extends StatelessWidget {
  const Plate(this.text, {super.key, this.size = 19, this.height = 44});
  final String text;
  final double size, height;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: SkinBox('name_tag', padding: EdgeInsets.symmetric(horizontal: height * .62), child: Center(widthFactor: 1, child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1, style: T.heading.copyWith(color: C.woodDark, fontSize: size))))),
      );
}

class IconPress extends StatelessWidget {
  const IconPress(this.icon, {super.key, required this.onTap, required this.label, this.size = 46, this.badge});
  final String icon, label;
  final VoidCallback? onTap;
  final double size;
  final String? badge;
  @override
  Widget build(BuildContext context) => Press(
        onTap: onTap,
        label: label,
        sound: switch (icon) { 'close' || 'home' => 'back', 'notebook' => 'page', _ => 'tap' },
        child: SizedBox(
          width: size + 4,
          height: size + 4,
          child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
            if (icon == 'close')
              Pic('ui/close', width: size, height: size)
            else ...[
              Container(
                width: size,
                height: size,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [C.goldLight, C.gold, C.goldDark]),
                  boxShadow: [BoxShadow(color: Color(0xAA000000), blurRadius: 6, offset: Offset(0, 4))],
                  border: Border.fromBorderSide(BorderSide(color: C.woodDark, width: 2)),
                ),
                padding: const EdgeInsets.all(3.5),
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(center: Alignment(-.3, -.5), radius: 1, colors: [Color(0xFF7A3A2C), Color(0xFF35141A)]),
                    border: Border.fromBorderSide(BorderSide(color: C.woodDark, width: 1.5)),
                  ),
                ),
              ),
              Pic('ui/$icon', width: size * .66, height: size * .66),
            ],
            if (badge != null)
              Positioned(
                right: -4,
                bottom: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(color: C.crimson, borderRadius: BorderRadius.circular(10), border: Border.all(color: C.cream, width: 1.5)),
                  child: Text(badge!, style: T.small.copyWith(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                ),
              ),
          ]),
        ),
      );
}

/// Dark wood board with brass corners. [title] hangs on it as a red ribbon.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.title, this.padding});
  final Widget child;
  final String? title;
  final EdgeInsets? padding;
  @override
  Widget build(BuildContext context) {
    final board = SkinBox('item_slot', scale: .62, padding: padding ?? EdgeInsets.fromLTRB(28, title == null ? 30 : 62, 28, 24), child: child);
    if (title == null) return board;
    return Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
      Padding(padding: const EdgeInsets.only(top: 44), child: board),
      Positioned(top: 0, child: Ribbon(title!)),
    ]);
  }
}

/// Old torn paper, slightly tilted, for notes and clues.
class Paper extends StatelessWidget {
  const Paper({super.key, required this.child, this.angle = 0, this.padding = const EdgeInsets.fromLTRB(26, 22, 26, 26)});
  final Widget child;
  final double angle;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Transform.rotate(angle: angle, child: SkinBox('paper_note', scale: .5, padding: padding, child: child));
}

class CoinPill extends StatelessWidget {
  const CoinPill({super.key});
  @override
  Widget build(BuildContext context) {
    final coins = Game.of(context).coins;
    return SizedBox(
      height: 42,
      child: Stack(clipBehavior: Clip.none, alignment: Alignment.centerLeft, children: [
        Padding(
          padding: const EdgeInsets.only(left: 16),
          child: SizedBox(
            height: 34,
            child: SkinBox(
              'name_tag',
              padding: const EdgeInsets.fromLTRB(32, 0, 20, 0),
              child: Center(
                widthFactor: 1,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: coins.toDouble()),
                  duration: const Duration(milliseconds: 600),
                  builder: (_, v, _) => Text('${v.round()}', style: T.heading.copyWith(color: C.woodDark, fontSize: 18)),
                ),
              ),
            ),
          ),
        ),
        const Pic('ui/coin', width: 42, height: 42),
      ]),
    );
  }
}

class Stars extends StatelessWidget {
  const Stars(this.lit, this.total, {super.key, this.size = 44, this.pop = false});
  final int lit, total;
  final double size;
  final bool pop;
  @override
  Widget build(BuildContext context) => Semantics(
        label: '$lit of $total stars',
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < total; i++)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: pop && i < lit ? 0 : 1, end: 1),
              duration: Duration(milliseconds: 450 + i * 280),
              curve: Interval(i * .25, 1, curve: Curves.elasticOut),
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Pic(i < lit ? 'ui/star_full' : 'ui/star_empty', width: size, height: size),
            ),
        ]),
      );
}

/// Fades and pops a card over a dark screen.
Future<R?> showCard<R>(BuildContext context, WidgetBuilder builder, {bool dismissible = true}) => showGeneralDialog<R>(
      context: context,
      barrierDismissible: dismissible,
      barrierLabel: 'Close',
      barrierColor: const Color(0xCC05070F),
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (c, _, _) => SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Material(type: MaterialType.transparency, child: SingleChildScrollView(clipBehavior: Clip.none, child: builder(c)))),
          ),
        ),
      ),
      transitionBuilder: (_, a, _, child) => FadeTransition(
        opacity: a,
        child: ScaleTransition(scale: Tween(begin: .8, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn)), child: child),
      ),
    );

Route<R> fadeRoute<R>(Widget page) => PageRouteBuilder<R>(
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
    );
