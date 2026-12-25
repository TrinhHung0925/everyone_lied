import 'package:flutter/material.dart';
import '../content/endings.dart';
import '../content/story.dart' show totalStars;
import '../core/game_state.dart';
import '../core/theme.dart';
import '../widgets/ambient.dart';
import '../widgets/sprite.dart';
import '../widgets/ui.dart';

class EndingView extends StatelessWidget {
  const EndingView(this.id, {super.key, required this.onAgain, required this.onHome, this.onNextCase});
  final String id;
  final VoidCallback onAgain, onHome;

  /// Opens the case that follows this ending.
  final VoidCallback? onNextCase;

  @override
  Widget build(BuildContext context) {
    final e = endingBook[id]!;
    final game = Game.of(context);
    return Stack(fit: StackFit.expand, children: [
      DriftArt('scenes/$id'),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x9905070F), Color(0x0005070F), Color(0x0005070F), Color(0xF205070F)], stops: [0, .22, .45, .82]))),
      if (e.good) const IgnorePointer(child: Sprite('fx/confetti', loop: false, alignment: Alignment.topCenter)),
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
          child: Column(children: [
            Text(e.good ? (id == 'end_two' ? 'CASE TWO CLOSED' : 'THE TRUE ENDING') : 'ENDINGS FOUND: ${game.endings.length} OF ${endingBook.length}', style: T.typed.copyWith(color: C.goldLight)),
            const Spacer(),
            Text(e.title, textAlign: TextAlign.center, style: T.title.copyWith(fontSize: 40, shadows: const [Shadow(blurRadius: 16, color: Colors.black)])),
            const SizedBox(height: 10),
            Text(e.quote, textAlign: TextAlign.center, style: T.body.copyWith(fontSize: 18, shadows: const [Shadow(blurRadius: 8, color: Colors.black)])),
            const SizedBox(height: 18),
            if (e.good) ...[
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Sprite('anim/pickle_dance', height: 96, width: 90),
                const SizedBox(width: 10),
                Column(children: [const Pic('ui/star_full', height: 40), Text('${game.stars.length} / $totalStars', style: T.heading)]),
                const SizedBox(width: 10),
                const Sprite('anim/biscuit_dance', height: 96, width: 90),
              ]),
              const SizedBox(height: 14),
              if (onNextCase != null) ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: GameButton('Case two: set sail', wide: true, icon: 'magnifier', onTap: onNextCase)),
              ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: GameButton('Main menu', wide: true, tone: onNextCase == null ? Tone.gold : Tone.dark, icon: 'home', onTap: onHome)),
            ] else ...[
              ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: GameButton('Accuse again', wide: true, tone: Tone.red, icon: 'accuse', onTap: onAgain)),
              ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: GameButton('Main menu', wide: true, tone: Tone.dark, icon: 'home', onTap: onHome)),
            ],
          ]),
        ),
      ),
    ]);
  }
}
