import 'package:flutter/material.dart';
import '../core/game_state.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/ambient.dart';
import '../widgets/sprite.dart';
import '../widgets/ui.dart';
import 'case_board.dart';
import 'game_screen.dart';

class TitleScreen extends StatelessWidget {
  const TitleScreen({super.key});

  Future<void> _play(BuildContext context) async {
    await Navigator.of(context).push(fadeRoute<void>(const GameScreen()));
    Sound.music('mansion');
  }

  void _board(BuildContext context) {
    void open() => Navigator.of(context).pushReplacement(fadeRoute<void>(const GameScreen()));
    Navigator.of(context).push(fadeRoute<void>(CaseBoard(onOpen: open, onHome: () => Navigator.pop(context))));
  }

  Future<void> _new(BuildContext context) async {
    final game = Game.read(context);
    if (game.started) {
      final yes = await showCard<bool>(
        context,
        (c) => Panel(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Sprite('anim/biscuit_suspicious', height: 130),
            Text('Start a new case?', style: T.heading),
            const SizedBox(height: 6),
            Text('Your clues and story place are erased. Coins, stars and endings stay.', textAlign: TextAlign.center, style: T.body.copyWith(fontSize: 15)),
            const SizedBox(height: 16),
            GameButton('New case', wide: true, tone: Tone.red, onTap: () => Navigator.pop(c, true)),
            GameButton('Keep my case', wide: true, tone: Tone.dark, onTap: () => Navigator.pop(c, false)),
          ]),
        ),
      );
      if (yes != true || !context.mounted) return;
    }
    game.newGame();
    _play(context);
  }

  @override
  Widget build(BuildContext context) {
    final game = Game.of(context);
    if (ModalRoute.isCurrentOf(context) ?? true) Sound.music('mansion');
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        const DriftArt('scenes/title'),
        const Storm(),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xAA05070F), Color(0x0005070F), Color(0x0005070F), Color(0xDD05070F)], stops: [0, .3, .62, 1]))),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 14),
            child: Column(children: [
              Row(children: [
                const CoinPill(),
                const Spacer(),
                IconPress('settings', label: 'Settings', onTap: () => showCard<void>(context, (_) => const _Settings())),
              ]),
              const SizedBox(height: 14),
              const _Logo(),
              const Spacer(),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Column(children: [
                  if (game.started) ...[
                    GameButton('Continue: Chapter ${game.chapter + 1}', wide: true, icon: 'magnifier', onTap: () => _play(context)),
                    Row(children: [
                      Expanded(child: GameButton('New case', wide: true, small: true, tone: Tone.dark, onTap: () => _new(context))),
                      const SizedBox(width: 10),
                      Expanded(child: GameButton('Case board', wide: true, small: true, tone: Tone.dark, onTap: () => _board(context))),
                    ]),
                  ] else
                    GameButton('Open the case', wide: true, icon: 'magnifier', onTap: () => _new(context)),
                ]),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Logo extends StatefulWidget {
  const _Logo();
  @override
  State<_Logo> createState() => _LogoState();
}

class _LogoState extends State<_Logo> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..forward();
  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  Widget _word(String text, double size, double from, double to, double tilt) {
    final a = CurvedAnimation(parent: _t, curve: Interval(from, to, curve: Curves.elasticOut));
    return ScaleTransition(
      scale: a,
      child: Transform.rotate(
        angle: tilt,
        child: Stack(children: [
          Text(text, style: T.title.copyWith(fontSize: size, foreground: Paint()..style = PaintingStyle.stroke ..strokeWidth = 11 ..strokeJoin = StrokeJoin.round ..color = C.woodDark)),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (r) => const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFF4CF), C.gold, Color(0xFFC98520)]).createShader(r),
            child: Text(text, style: T.title.copyWith(fontSize: size)),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        label: 'Everyone Lied',
        child: ExcludeSemantics(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(children: [
              _word('Everyone', 62, 0, .7, -.03),
              Transform.translate(offset: const Offset(0, -12), child: _word('LIED', 92, .25, 1, .02)),
            ]),
          ),
        ),
      );
}

class _Settings extends StatelessWidget {
  const _Settings();
  @override
  Widget build(BuildContext context) {
    final game = Game.of(context);
    return Panel(
      title: 'Settings',
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        GameButton(game.music ? 'Music: on' : 'Music: off', icon: game.music ? 'sound_on' : 'sound_off', wide: true, tone: game.music ? Tone.green : Tone.dark, onTap: game.toggleMusic),
        GameButton(game.narrator ? 'Narrator: on' : 'Narrator: off', icon: 'chat', wide: true, tone: game.narrator ? Tone.green : Tone.dark, onTap: () {
          game.toggleNarrator();
          if (!game.narrator) Sound.hush();
        }),
        GameButton(game.sounds ? 'Sounds: on' : 'Sounds: off', icon: game.sounds ? 'sound_on' : 'sound_off', wide: true, tone: game.sounds ? Tone.green : Tone.dark, onTap: game.toggleSounds),
        GameButton(game.haptics ? 'Vibration: on' : 'Vibration: off', wide: true, tone: game.haptics ? Tone.green : Tone.dark, onTap: game.toggleHaptics),
        GameButton('Close', wide: true, onTap: () => Navigator.pop(context)),
      ]),
    );
  }
}
