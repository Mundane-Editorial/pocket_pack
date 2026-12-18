import 'package:pocket_pack/data/repositories/library.dart';
import 'package:pocket_pack/data/repositories/saves.dart';
import 'package:pocket_pack/game/engine/session.dart';
import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pack/app/app.dart';
import 'package:pocket_pack/app/bootstrap.dart';
import 'package:pocket_pack/models/level.dart';
import 'package:pocket_pack/services/services.dart';

class _Settings implements Settings {
  bool sound = true;
  @override
  Future<bool> soundEnabled() async => sound;
  @override
  Future<void> setSound(bool enabled) async {
    sound = enabled;
  }
}

class _Library implements Library, Saves {
  @override
  Saves get saves => this;
  @override
  Future<String?> load(String id) async => null;
  @override
  Future<void> write(Session session) async {}
  @override
  Future<int> coins() async => 100;
  @override
  Future<Level> firstLevel() async => Level.parse(
    '{"schemaVersion":1,"id":"demo","title":"Demo","board":{"rows":6,"columns":6,"blockedCells":[]}}',
  );
}

void main() {
  testWidgets('Home opens the Flame board and returns', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWithValue(_Settings()),
          libraryProvider.overrideWith((ref) async => _Library()),
        ],
        child: const PocketApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Demo'), findsOneWidget);
    await tester.tap(find.byTooltip('Mute sound'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Enable sound'), findsOneWidget);
    await tester.tap(find.text('Open suitcase'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.byWidgetPredicate((w) => w is GameWidget), findsOneWidget);
    final board = tester.getRect(
      find.byWidgetPredicate((w) => w is GameWidget),
    );
    Future<void> drag(int r, int c) async {
      final g = await tester.startGesture(
        tester.getCenter(find.byKey(const ValueKey('piece0'))),
      );
      await g.moveBy(const Offset(0, -25));
      await tester.pump();
      await g.moveTo(
        board.topLeft +
            Offset(
              (c + .5) * board.width / 6,
              (r + .5) * board.height / 6 + 34,
            ),
      );
      await tester.pump();
      await g.up();
      await tester.pump();
    }

    await drag(5, 5);
    expect(find.textContaining('0 moves'), findsOneWidget);
    await drag(0, 0);
    expect(find.textContaining('1 move'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(find.textContaining('0 / 6'), findsOneWidget);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    await tester.tap(find.text('Resume'));
    await tester.pump();
    await tester.tap(find.byTooltip('Restart'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Restart'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    Future<void> place(int id, int r, int c, {int turns = 0}) async {
      await tester.tap(find.byKey(ValueKey('piece$id')));
      await tester.pump();
      for (int i = 0; i < turns; i++) {
        await tester.tap(find.text('Rotate'));
        await tester.pump();
      }
      await tester.tapAt(
        board.topLeft +
            Offset((c + .5) * board.width / 6, (r + .5) * board.height / 6),
      );
      await tester.pump();
    }

    await place(5, 0, 0);
    await place(3, 0, 1);
    await place(4, 2, 1);
    await place(0, 3, 1);
    // The twice-rotated shirt's anchor is occupied by the camera.
    await place(1, 3, 3, turns: 2);
    await place(2, 3, 0);
    expect(find.text('All packed!'), findsOneWidget);
    expect(find.text('★★★'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Open suitcase'), findsOneWidget);
  });
}
