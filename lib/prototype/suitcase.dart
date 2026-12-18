import 'dart:math';

import 'package:material_ui/material_ui.dart';

const forest = Color(0xff456c57),
    ink = Color(0xff293b34),
    sage = Color(0xffb8d8ba),
    apricot = Color(0xffeaa66b);
const names = ['Camera', 'Book', 'Bottle'];
typedef Piece = ({int cell, bool turned});

class Bag {
  Map<int, Piece> placed = {};
  final history = <Map<int, Piece>>[];
  int selected = 0, moves = 0;
  bool turned = false, hinted = false, practiced = false;
  int get width => selected == 0 || selected == 1 && !turned ? 2 : 1;
  int get height => selected == 1 && !turned ? 1 : 2;
  void select(int id) {
    selected = id;
    turned = placed[id]?.turned ?? false;
  }

  Set<int> cells(int id, Piece p) => {
    p.cell,
    if (id == 0 || id == 1 && !p.turned) p.cell + 1,
    if (id != 1 || p.turned) p.cell + 4,
    if (id == 0) p.cell + 5,
  };
  bool fits(int cell) {
    if (cell < 0 || cell % 4 + width > 4 || cell ~/ 4 + height > 4) {
      return false;
    }
    final mask = cells(selected, (cell: cell, turned: turned));
    return !placed.entries.any(
      (e) => e.key != selected && cells(e.key, e.value).any(mask.contains),
    );
  }
}

class Suitcase extends StatefulWidget {
  const Suitcase({
    super.key,
    required this.bag,
    required this.practice,
    required this.accent,
    required this.finish,
  });
  final Bag bag;
  final bool practice;
  final Color accent;
  final VoidCallback finish;
  @override
  State<Suitcase> createState() => _Suitcase();
}

class _Suitcase extends State<Suitcase> {
  Bag get b => widget.bag;
  final board = GlobalKey();
  int? ghost;
  String note = '';
  void select(int i) => setState(() {
    b.select(i);
    ghost = null;
    note = '';
  });
  void track(Offset point) {
    final box = board.currentContext!.findRenderObject()! as RenderBox;
    final p = box.globalToLocal(point);
    final unit = box.size.width / 4;
    setState(
      () => ghost = (Offset.zero & box.size).contains(p)
          ? (p.dy / unit).floor() * 4 + (p.dx / unit).floor()
          : null,
    );
  }

  void place(int cell) {
    setState(() {
      ghost = null;
      if (!b.fits(cell)) {
        note = '× Try a clear space inside the case';
        return;
      }
      if (widget.practice && b.selected == 1 && !b.practiced) {
        note = 'Rotate the book first';
        return;
      }
      final next = (cell: cell, turned: b.turned);
      if (b.placed[b.selected] == next) return;
      b.history.add({...b.placed});
      b.placed[b.selected] = next;
      b.moves++;
      note = '';
      if (b.placed.length < 3) {
        b.select(
          names.asMap().keys.firstWhere((i) => !b.placed.containsKey(i)),
        );
      }
    });
    if (b.placed.length == 3) widget.finish();
  }

  Widget tile(int i, bool tray) {
    final turned =
        i == 1 && (i == b.selected ? b.turned : b.placed[i]?.turned == true);
    return Semantics(
      label: names[i],
      button: true,
      selected: b.selected == i,
      child: GestureDetector(
        onTap: () => select(i),
        onPanStart: (_) => select(i),
        onPanUpdate: (d) => track(d.globalPosition),
        onPanCancel: () => setState(() => ghost = null),
        onPanEnd: (_) {
          if (ghost != null) place(ghost!);
        },
        child: Container(
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: [
              apricot,
              const Color(0xffadc9d6),
              const Color(0xffe6c4bf),
            ][i],
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: b.selected == i ? ink : Colors.white,
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x24000000), offset: Offset(0, 3)),
            ],
          ),
          child: Center(
            child: RotatedBox(
              quarterTurns: turned ? 1 : 0,
              child: Icon(
                [
                  Icons.camera_alt_rounded,
                  Icons.menu_book,
                  Icons.water_drop,
                ][i],
                color: ink,
                size: tray ? 30 : 36,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget grid(double size) {
    final u = size / 4;
    final valid = ghost != null && b.fits(ghost!);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: forest,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33293b34),
            offset: Offset(0, 6),
            blurRadius: 8,
          ),
        ],
      ),
      child: SizedBox.square(
        key: board,
        dimension: size,
        child: Stack(
          children: [
            for (int i = 0; i < 16; i++)
              Positioned(
                left: i % 4 * u,
                top: i ~/ 4 * u,
                width: u,
                height: u,
                child: GestureDetector(
                  key: ValueKey('cell$i'),
                  onTap: () => place(i),
                  child: Container(
                    margin: const EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      color: const Color(0xffefeadb),
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                ),
              ),
            for (final e in b.placed.entries)
              Positioned(
                left: e.value.cell % 4 * u,
                top: e.value.cell ~/ 4 * u,
                width:
                    (e.key == 0 || e.key == 1 && !e.value.turned ? 2 : 1) * u,
                height: (e.key == 1 && !e.value.turned ? 1 : 2) * u,
                child: tile(e.key, false),
              ),
            if (ghost != null)
              Positioned(
                left: ghost! % 4 * u,
                top: ghost! ~/ 4 * u,
                width: b.width * u,
                height: b.height * u,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      color: (valid ? sage : apricot).withAlpha(220),
                      border: Border.all(color: ink, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.topLeft,
                    child: Icon(valid ? Icons.check : Icons.close, color: ink),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final size = max(160.0, min(c.maxWidth - 20, c.maxHeight - 250));
      final help = ghost != null
          ? b.fits(ghost!)
                ? '✓ Release to pack'
                : '× Does not fit'
          : note.isNotEmpty
          ? note
          : widget.practice && b.selected == 1 && !b.practiced
          ? 'Rotate the book first'
          : 'Drag or tap to place the ${names[b.selected].toLowerCase()}';
      return SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Text(
              'WEEKEND BAG   •   ${3 - b.placed.length} LEFT',
              style: const TextStyle(
                letterSpacing: 1.8,
                color: forest,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            grid(size),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Semantics(
                liveRegion: true,
                child: Text(help, textAlign: TextAlign.center),
              ),
            ),
            Container(
              height: 64,
              decoration: BoxDecoration(
                color: widget.accent,
                borderRadius: BorderRadius.circular(18),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  for (int i = 0; i < 3; i++)
                    Expanded(
                      child: b.placed.containsKey(i)
                          ? const Icon(Icons.check_circle_outline)
                          : tile(i, true),
                    ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: b.selected != 1
                      ? null
                      : () => setState(() {
                          b.turned = !b.turned;
                          b.practiced = true;
                          ghost = null;
                          note = '';
                        }),
                  child: const Text('Rotate'),
                ),
                TextButton(
                  onPressed: b.history.isEmpty
                      ? null
                      : () => setState(() {
                          b.placed = b.history.removeLast();
                          b.select(
                            names.asMap().keys.firstWhere(
                              (i) => !b.placed.containsKey(i),
                            ),
                          );
                          note = '';
                          ghost = null;
                        }),
                  child: const Text('Undo'),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    if (widget.practice && b.selected == 1 && !b.practiced) {
                      note = 'Rotate the book first';
                      return;
                    }
                    ghost = List.generate(
                      16,
                      (i) => i,
                    ).where(b.fits).firstOrNull;
                    if (ghost != null) {
                      b.hinted = true;
                    } else {
                      note = 'Undo a move to make space';
                    }
                  }),
                  child: const Text('Hint'),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
