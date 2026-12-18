import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../../game/pocket_pack_game.dart';
import '../../models/level.dart';
import '../../core/theme/theme.dart';

class GameScreen extends StatelessWidget {
  final Level level;
  const GameScreen(this.level, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(level.title)),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'SUITCASE   /   01',
              style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Flexible(
              child: Center(
                heightFactor: 1,
                child: AspectRatio(
                  aspectRatio: level.columns / level.rows,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: forest,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Semantics(
                      label:
                          '${level.rows} by ${level.columns} grid, ${level.blocked.length} blocked spaces',
                      child: GameWidget.controlled(
                        gameFactory: () => PocketPackGame(level),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Board preview  ·  × marks a blocked space',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ),
  );
}
