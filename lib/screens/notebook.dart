import 'package:flutter/material.dart';
import '../content/clues.dart';
import '../core/game_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'search_view.dart';

/// Opens the notebook to read.
Future<void> openNotebook(BuildContext context) => _sheet<void>(context, const _Notebook());

/// Opens the notebook to choose a clue. Returns its id, or null.
Future<String?> pickClue(BuildContext context, {required String title, required String action}) => _sheet<String>(context, _Notebook(title: title, action: action));

Future<R?> _sheet<R>(BuildContext context, Widget child) => showModalBottomSheet<R>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 620),
      builder: (c) => FractionallySizedBox(heightFactor: .8, child: child),
    );

class _Notebook extends StatelessWidget {
  const _Notebook({this.title = 'Nell\'s Notebook', this.action});
  final String title;
  final String? action;

  @override
  Widget build(BuildContext context) {
    final game = Game.of(context), have = game.clues;
    final list = [for (final id in clueOrder(game.chapter)) if (have.contains(id)) clueBook[id]!].reversed.toList();
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF6B3A22),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: C.gold, width: 3)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
      child: Column(children: [
        Row(children: [
          const SizedBox(width: 50),
          Expanded(child: Center(child: Plate(title))),
          IconPress('close', label: 'Close', size: 42, onTap: () => Navigator.pop(context)),
        ]),
        const SizedBox(height: 10),
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              gradient: RadialGradient(radius: 1.2, colors: [Color(0xFFFFF6DE), C.creamDark]),
            ),
            child: list.isEmpty
                ? Center(child: Padding(padding: const EdgeInsets.all(30), child: Text('Nothing yet.\nThe truth is under a cushion somewhere.', textAlign: TextAlign.center, style: T.hand)))
                : GridView.builder(
                    padding: EdgeInsets.fromLTRB(12, 14, 12, 20 + MediaQuery.paddingOf(context).bottom),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 136, mainAxisExtent: 156, crossAxisSpacing: 10, mainAxisSpacing: 12),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _tile(context, list[i], i),
                  ),
          ),
        ),
      ]),
    );
  }

  Widget _tile(BuildContext context, Clue clue, int i) => Press(
        label: clue.title,
        onTap: () => showCard<void>(context, (c) => ClueCard(clue, action: action, onAction: action == null ? null : () => Navigator.pop(context, clue.id))),
        child: Transform.rotate(
          angle: const [-.01, .05, .02, .07][i % 4],
          child: AspectRatio(
            aspectRatio: 300 / 353,
            child: LayoutBuilder(
              builder: (_, box) {
                final w = box.maxWidth, h = box.maxHeight;
                return Stack(children: [
                  Positioned.fill(child: Pic('ui/polaroid', width: w, height: h, fit: BoxFit.fill)),
                  Positioned(left: w * .13, right: w * .12, top: h * .22, height: h * .55, child: Pic(clue.image, cacheWidth: 320)),
                  Positioned(left: w * .09, right: w * .07, top: h * .805, height: h * .15, child: FittedBox(fit: BoxFit.scaleDown, child: Text(clue.title, style: T.hand.copyWith(fontSize: 20)))),
                ]);
              },
            ),
          ),
        ),
      );
}
