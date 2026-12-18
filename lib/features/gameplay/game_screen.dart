import 'dart:math';

import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../data/repositories/saves.dart';
import '../../game/engine/session.dart';
import '../../game/pocket_pack_game.dart';
import '../../models/level.dart';

const colors = [
  peach,
  Color(0xffa5cbe3),
  Color(0xffe7a8a0),
  Color(0xffc6b8e2),
  Color(0xffefd079),
  sage,
];
const icons = [
  Icons.camera_alt,
  Icons.checkroom,
  Icons.hiking,
  Icons.menu_book,
  Icons.waves,
  Icons.water_drop,
];

class GameScreen extends StatefulWidget {
  final Level level;
  final Saves saves;
  const GameScreen(this.level, this.saves, {super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late final game = PocketPackGame(widget.level);
  final boardKey = GlobalKey();
  late Session s;
  bool ready = false, failed = false, dirty = false;
  int selected = 0, turn = 0;
  Move? ghost;
  int? pointer;
  Offset start = Offset.zero;
  bool dragging = false;
  String message = '';
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  Future<void> load() async {
    try {
      final data = await widget.saves.load(widget.level.id);
      if (!mounted) return;
      s = data == null
          ? Session(widget.level)
          : Session.restore(widget.level, data);
      setState(() {
        ready = true;
        failed = false;
        next();
      });
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  Future<void> save() async {
    try {
      await widget.saves.write(s);
      if (mounted && dirty) setState(() => dirty = false);
    } catch (_) {
      if (mounted) setState(() => dirty = true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (ready && s.status == Status.playing) {
      s.pause();
      save();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (ready &&
        state != AppLifecycleState.resumed &&
        s.status == Status.playing) {
      pause();
    }
  }

  void pause() {
    setState(() {
      pointer = null;
      ghost = null;
      s.pause();
    });
    save();
  }

  void select(int id) {
    selected = id;
    turn = s.placed[id]?.turn ?? 0;
    ghost = null;
    message = '';
  }

  void next() => select(
    List.generate(
      s.pieces.length,
      (i) => i,
    ).firstWhere((i) => !s.placed.containsKey(i), orElse: () => 0),
  );
  void restart() {
    s.restart();
    next();
    save();
    setState(() {});
  }

  Future<void> confirmRestart() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Restart suitcase?'),
        content: const Text('Your current layout and moves will be cleared.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Restart'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) restart();
  }

  Move at(int r, int c) => (id: selected, row: r, col: c, turn: turn);
  void drop(Move m) {
    if (s.status != Status.playing) return;
    setState(() {
      ghost = null;
      if (s.place(m)) {
        next();
        save();
      } else {
        message = s.placed[m.id] == m
            ? 'Already packed here'
            : '× Try a clear space inside the case';
      }
    });
  }

  void rotate() {
    if (pointer != null) return;
    setState(() {
      ghost = null;
      message = '';
      if (s.placed.containsKey(selected)) {
        if (!s.rotate(selected)) {
          message = '× No room to turn here';
          return;
        }
        turn = s.placed[selected]!.turn;
        save();
      } else {
        turn = (turn + 1) % s.pieces[selected].poses.length;
      }
    });
  }

  void hint() {
    if (pointer != null) return;
    setState(() {
      final m = s.hint();
      if (m == null) {
        message = 'Try undoing a move to make room';
        ghost = null;
        return;
      }
      select(m.id);
      turn = m.turn;
      ghost = m;
      save();
    });
  }

  Widget touch({required Widget child, required int? id, Cell? cell}) {
    void tap() {
      if (ghost != null && cell != null && s.cells(ghost!).contains(cell)) {
        drop(ghost!);
        return;
      }
      // A normalized L or T can have an unoccupied upper-left corner.
      if (cell != null && s.fits(at(cell.$1, cell.$2)) && id != selected) {
        drop(at(cell.$1, cell.$2));
        return;
      }
      if (id != null) {
        setState(() {
          if (id != selected) {
            select(id);
          } else {
            ghost = null;
            message = '';
          }
        });
      } else if (cell != null) {
        drop(at(cell.$1, cell.$2));
      }
    }

    return Semantics(
      button: true,
      onTap: tap,
      label: cell == null
          ? s.pieces[id!].name
          : 'Row ${cell.$1 + 1}, column ${cell.$2 + 1}, ${id == null
                ? widget.level.blocked.contains(cell)
                      ? "blocked"
                      : "empty"
                : s.pieces[id].name}',
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) {
          if (pointer != null) return;
          pointer = e.pointer;
          start = e.position;
          dragging = false;
        },
        onPointerMove: (e) {
          if (pointer != e.pointer) return;
          if (!dragging && (e.position - start).distance < 8) return;
          setState(() {
            if (!dragging && id != null) {
              if (selected != id) select(id);
            }
            dragging = true;
            final box =
                boardKey.currentContext!.findRenderObject()! as RenderBox;
            final pos = box.globalToLocal(e.position) - const Offset(0, 34);
            ghost = at(
              (pos.dy / box.size.height * s.level.rows).floor(),
              (pos.dx / box.size.width * s.level.columns).floor(),
            );
          });
        },
        onPointerCancel: (e) {
          if (pointer == e.pointer) {
            setState(() {
              pointer = null;
              ghost = null;
            });
          }
        },
        onPointerUp: (e) {
          if (pointer != e.pointer) return;
          pointer = null;
          if (dragging) {
            dragging = false;
            if (ghost != null) drop(ghost!);
          } else {
            tap();
          }
        },
        child: child,
      ),
    );
  }

  Widget board(double size) {
    final grid = s.board;
    final mask = ghost == null ? <Cell>[] : s.cells(ghost!).toList();
    final legal = ghost != null && s.fits(ghost!);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: forest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x33293b34), offset: Offset(0, 5)),
        ],
      ),
      child: SizedBox.square(
        key: boardKey,
        dimension: size,
        child: Stack(
          children: [
            Positioned.fill(child: GameWidget(game: game)),
            for (int r = 0; r < s.level.rows; r++)
              for (int c = 0; c < s.level.columns; c++)
                Positioned(
                  top: r * size / s.level.rows,
                  left: c * size / s.level.columns,
                  width: size / s.level.columns,
                  height: size / s.level.rows,
                  child: touch(
                    id: grid[r][c] > 0 ? grid[r][c] - 1 : null,
                    cell: (r, c),
                    child: cellView(
                      grid[r][c] - 1,
                      mask.contains((r, c)),
                      legal,
                      (r, c),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget cellView(int id, bool preview, bool valid, Cell cell) {
    if (id < 0 && !preview) return const SizedBox.expand();
    final highlight = preview || id == selected;
    return Container(
      margin: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        color: preview ? (valid ? sage : apricotWarning) : colors[id],
        borderRadius: BorderRadius.circular(8),
        border: highlight ? Border.all(color: ink, width: 2) : null,
      ),
      child: preview
          ? Icon(valid ? Icons.check : Icons.close, color: ink)
          : s.cells(s.placed[id]!).first == cell
          ? Icon(icons[id], color: ink)
          : null,
    );
  }

  static const apricotWarning = Color(0xffffa88c);
  Widget tray(int id) {
    final packed = s.placed.containsKey(id);
    final pose =
        s.pieces[id].poses[id == selected ? turn : s.placed[id]?.turn ?? 0];
    return touch(
      id: id,
      child: Container(
        key: ValueKey('piece$id'),
        margin: const EdgeInsets.all(3),
        height: 59,
        decoration: BoxDecoration(
          color: packed ? sage : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: id == selected ? Border.all(color: forest, width: 2) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  packed ? Icons.check_circle : icons[id],
                  size: 18,
                  color: ink,
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 32,
                  height: 28,
                  child: Stack(
                    children: [
                      for (final (r, c) in pose)
                        Positioned(
                          left: c * 7,
                          top: r * 7,
                          child: Container(
                            width: 6.5,
                            height: 6.5,
                            color: colors[id],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            Text(
              s.pieces[id].name,
              style: const TextStyle(
                color: ink,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget controls() {
    final enabled = pointer == null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        TextButton(
          onPressed: enabled && s.pieces[selected].poses.length > 1
              ? rotate
              : null,
          child: const Text('Rotate'),
        ),
        TextButton(
          onPressed: enabled && s.canUndo
              ? () {
                  setState(() {
                    s.undo();
                    next();
                    save();
                  });
                }
              : null,
          child: const Text('Undo'),
        ),
        TextButton(onPressed: enabled ? hint : null, child: const Text('Hint')),
        IconButton(
          tooltip: 'Restart',
          onPressed: enabled ? confirmRestart : null,
          icon: const Icon(Icons.restart_alt),
        ),
      ],
    );
  }

  Widget panel() {
    final done = s.status == Status.completed;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Icon(
              done ? Icons.luggage : Icons.pause_circle,
              size: 82,
              color: forest,
            ),
            Text(
              done ? 'All packed!' : 'Paused',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            if (done)
              Text(
                '★' * s.stars,
                style: const TextStyle(fontSize: 40, color: forest),
              ),
            Text(
              '${s.moves} ${s.moves == 1 ? 'move' : 'moves'}  ·  ${s.hints} hints  ·  ${s.elapsed ~/ 1000}s',
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: done ? restart : () => setState(s.resume),
              child: Text(done ? 'Play again' : 'Resume'),
            ),
            if (!done)
              TextButton(
                onPressed: confirmRestart,
                child: const Text('Restart'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Home'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playing = ready && s.status == Status.playing;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.level.title),
        actions: [
          if (playing)
            IconButton(
              tooltip: 'Pause',
              onPressed: pause,
              icon: const Icon(Icons.pause_circle_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: !ready
            ? Center(
                child: failed
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Could not restore this suitcase.'),
                          TextButton(
                            onPressed: load,
                            child: const Text('Retry'),
                          ),
                          TextButton(
                            onPressed: () async {
                              if (await showDialog<bool>(
                                        context: context,
                                        builder: (c) => AlertDialog(
                                          title: const Text(
                                            'Replace unreadable save?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(c),
                                              child: const Text('Cancel'),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(c, true),
                                              child: const Text('Replace'),
                                            ),
                                          ],
                                        ),
                                      ) ==
                                      true &&
                                  mounted) {
                                s = Session(widget.level);
                                setState(() => ready = true);
                                save();
                              }
                            },
                            child: const Text('Start over'),
                          ),
                        ],
                      )
                    : const CircularProgressIndicator(),
              )
            : Column(
                children: [
                  if (dirty)
                    TextButton(
                      onPressed: save,
                      child: const Text('Save failed · Retry'),
                    ),
                  Expanded(
                    child: !playing
                        ? panel()
                        : LayoutBuilder(
                            builder: (context, c) {
                              final size = min(
                                390.0,
                                min(
                                  c.maxWidth - 40,
                                  max(180.0, c.maxHeight - 288),
                                ),
                              );
                              final name = s.pieces[selected].name;
                              final help = ghost != null
                                  ? s.fits(ghost!)
                                        ? dragging
                                              ? '✓ Release to pack'
                                              : 'Tap the marked cells for $name'
                                        : '× Does not fit'
                                  : message.isNotEmpty
                                  ? message
                                  : '$name · Drag or tap a square';
                              return Center(
                                child: SingleChildScrollView(
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      maxWidth: 440,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          '${s.placed.length} / ${s.pieces.length} packed    •    ${s.moves} ${s.moves == 1 ? 'move' : 'moves'}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: forest,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        board(size),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                          child: Semantics(
                                            liveRegion: true,
                                            child: Text(
                                              help,
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                        for (int i = 0; i < 6; i += 3)
                                          Row(
                                            children: [
                                              for (int j = i; j < i + 3; j++)
                                                Expanded(child: tray(j)),
                                            ],
                                          ),
                                        controls(),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
