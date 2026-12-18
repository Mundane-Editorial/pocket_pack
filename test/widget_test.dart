import 'package:flame/game.dart';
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

void main() {
  testWidgets('Home opens the Flame board and returns', (tester) async {
    final level = Level.parse(
      '{"schemaVersion":1,"id":"demo","title":"Demo","board":{"rows":6,"columns":6,"blockedCells":[]}}',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWithValue(_Settings()),
          startupProvider.overrideWith(
            (ref) async => (
              level: level,
              coins: 100,
              sound: await ref.watch(settingsProvider).soundEnabled(),
            ),
          ),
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
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Open suitcase'), findsOneWidget);
  });
}
