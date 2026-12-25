import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/assets.dart';
import 'core/game_state.dart';
import 'core/sound.dart';
import 'core/theme.dart';
import 'screens/title_screen.dart';
import 'widgets/skin.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PaintingBinding.instance.imageCache.maximumSizeBytes = 150 << 20;
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  await Future.wait([Art.load(), Skins.load()]);
  final state = await GameState.open();
  runApp(EveryoneLiedApp(state: state));
  // The first screen does not wait for the sounds.
  Sound.open(state);
}

class EveryoneLiedApp extends StatelessWidget {
  const EveryoneLiedApp({super.key, required this.state});
  final GameState state;
  @override
  Widget build(BuildContext context) => Game(
        state: state,
        child: MaterialApp(title: 'Everyone Lied', debugShowCheckedModeBanner: false, theme: buildTheme(), builder: (_, child) => MediaQuery.withClampedTextScaling(maxScaleFactor: 1.15, child: child!), home: const TitleScreen()),
      );
}
