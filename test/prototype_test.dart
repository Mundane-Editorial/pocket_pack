import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_pack/prototype.dart';

void main() {
  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(430, 932),
  ]) {
    testWidgets('Pack a suitcase at $size', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(const PocketPreview());
      await t.pumpAndSettle();
      Future<void> press(String label) async {
        final f = find.text(label);
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      Finder cell(int i) => find.byKey(ValueKey('cell$i'));
      Future<void> drag(int i, String feedback) async {
        final start = t.getCenter(find.byIcon(Icons.camera_alt_rounded));
        final g = await t.startGesture(start);
        await g.moveBy(const Offset(0, -25));
        await g.moveTo(t.getCenter(cell(i)));
        await t.pump();
        expect(find.text(feedback), findsOneWidget);
        await g.up();
        await t.pumpAndSettle();
      }

      await press('Try packing');
      await drag(15, '× Does not fit');
      await drag(0, '✓ Release to pack');
      await press('Rotate');
      await t.tap(cell(2));
      await t.pumpAndSettle();
      await t.tap(cell(3));
      await t.pumpAndSettle();
      await press('Play level 1');
      await drag(0, '✓ Release to pack');
      await press('Undo');
      await drag(0, '✓ Release to pack');
      await t.tap(find.byTooltip('Pause'));
      await t.pumpAndSettle();
      await press('Home');
      await press('Continue');
      expect(find.textContaining('2 LEFT'), findsOneWidget);
      await t.tap(cell(2));
      await t.pumpAndSettle();
      await t.tap(cell(8));
      await t.pumpAndSettle();
      expect(find.text('+30 coins'), findsOneWidget);
      await press('Bonus · 20 coins');
      await press('Close');
      await press('Next level');
      expect(find.text('Level 2'), findsOneWidget);
      await t.tap(find.byTooltip('Pause'));
      await t.pumpAndSettle();
      await press('Restart');
      await press('Cancel');
      await press('Home');
      await press('Shop');
      await press('Buy sunset');
      await press('Buy');
      expect(find.text('Use sage'), findsOneWidget);
    });
  }
}
