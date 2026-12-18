import 'dart:convert';
import 'dart:math';

import '../../models/level.dart';

typedef Cell = (int, int); // row, column
typedef Move = ({int id, int row, int col, int turn});

enum Status { playing, paused, completed }

class Piece {
  final String name;
  final List<List<Cell>> poses = [];
  final Set<Cell>? zone;
  final List<Set<Cell>> compartments;
  Piece(
    this.name,
    List<String> mask, {
    bool upright = false,
    this.zone,
    this.compartments = const [],
  }) {
    var cells = [
      for (int r = 0; r < mask.length; r++)
        for (int c = 0; c < mask[r].length; c++)
          if (mask[r][c] == '#') (r, c),
    ];
    for (var i = 0; i < (upright ? 1 : 4); i++) {
      cells.sort(
        (a, b) => a.$1 == b.$1 ? a.$2.compareTo(b.$2) : a.$1.compareTo(b.$1),
      );
      if (poses.any((p) => p.toString() == cells.toString())) break;
      poses.add(List.unmodifiable(cells));
      final last = cells.map((p) => p.$1).reduce(max);
      cells = [for (final (r, c) in cells) (c, last - r)];
    }
  }
}

// One teaching fixture. The level loader takes over object definitions in P4.
final weekend = [
  Piece('Camera', ['###', '###']),
  Piece('Shirt', ['###', '.#.', '.#.']),
  Piece('Boot', ['#..', '#..', '###']),
  Piece('Book', ['##', '##']),
  Piece('Scarf', ['####']),
  Piece('Bottle', ['#', '#', '#'], upright: true),
];

class Session {
  final Level level;
  final List<Piece> pieces;
  final _history = <Move>[];
  final _placed = <int, Move>{};
  Map<int, Move> get placed => Map.unmodifiable(_placed);
  final Stopwatch _clock = Stopwatch()..start();
  int _base = 0;
  int get elapsed => _base + _clock.elapsedMilliseconds;
  int moves = 0, hints = 0;
  Status _status = Status.playing;
  Status get status => _status;
  bool get canUndo => _history.isNotEmpty && status == Status.playing;
  int get stars => status != Status.completed
      ? 0
      : hints == 0 && moves <= pieces.length
      ? 3
      : hints <= 1
      ? 2
      : 1;
  Session(this.level, {List<Piece>? objects}) : pieces = objects ?? weekend;
  Iterable<Cell> cells(Move m) sync* {
    for (final (r, c) in pieces[m.id].poses[m.turn]) {
      yield (r + m.row, c + m.col);
    }
  }

  List<List<int>> get board {
    final grid = List.generate(
      level.rows,
      (_) => List.filled(level.columns, 0),
    );
    for (final (r, c) in level.blocked) {
      grid[r][c] = -1;
    }
    for (final m in _placed.values) {
      for (final (r, c) in cells(m)) {
        grid[r][c] = m.id + 1;
      }
    }
    return grid;
  }

  bool fits(Move m) {
    if (m.id < 0 || m.id >= pieces.length) return false;
    final p = pieces[m.id];
    if (m.turn < 0 || m.turn >= p.poses.length) return false;
    final grid = board;
    for (final (r, c) in cells(m)) {
      if (r < 0 ||
          r >= level.rows ||
          c < 0 ||
          c >= level.columns ||
          (grid[r][c] != 0 && grid[r][c] != m.id + 1) ||
          (p.zone != null && !p.zone!.contains((r, c)))) {
        return false;
      }
    }
    return p.compartments.isEmpty ||
        p.compartments.any((zone) => zone.containsAll(cells(m)));
  }

  bool place(Move m) {
    if (status != Status.playing || _placed[m.id] == m || !fits(m)) {
      return false;
    }
    _placed[m.id] = m;
    _history.add(m);
    moves++;
    if (_placed.length == pieces.length && _placed.values.every(fits)) {
      _status = Status.completed;
      _clock.stop();
    }
    return true;
  }

  bool rotate(int id) {
    final m = _placed[id];
    if (m == null) return false;
    return place((
      id: id,
      row: m.row,
      col: m.col,
      turn: (m.turn + 1) % pieces[id].poses.length,
    ));
  }

  bool undo() {
    if (!canUndo) return false;
    final id = _history.removeLast().id;
    _placed.remove(id);
    for (final m in _history.reversed) {
      if (m.id == id) {
        _placed[id] = m;
        break;
      }
    }
    return true;
  }

  void restart() {
    _history.clear();
    _placed.clear();
    moves = hints = _base = 0;
    _status = Status.playing;
    _clock
      ..reset()
      ..start();
  }

  void pause() {
    if (status == Status.playing) {
      _clock.stop();
      _status = Status.paused;
    }
  }

  void resume() {
    if (status == Status.paused) {
      _status = Status.playing;
      _clock.start();
    }
  }

  // Search only unplaced pieces. A candidate is offered after a full continuation.
  Move? hint({int budget = 50000}) {
    if (status != Status.playing) return null;
    final groups = <List<(Move, int)>>[];
    for (int id = 0; id < pieces.length; id++) {
      if (_placed.containsKey(id)) continue;
      final options = <(Move, int)>[];
      for (int turn = 0; turn < pieces[id].poses.length; turn++) {
        for (int r = 0; r < level.rows; r++) {
          for (int c = 0; c < level.columns; c++) {
            final m = (id: id, row: r, col: c, turn: turn);
            if (fits(m)) {
              options.add((
                m,
                cells(m).fold<int>(
                  0,
                  (bits, p) => bits | (1 << (p.$1 * level.columns + p.$2)),
                ),
              ));
            }
          }
        }
      }
      groups.add(options);
    }
    groups.sort((a, b) => a.length.compareTo(b.length));
    bool solve(int depth, int mask) {
      if (depth == groups.length) return true;
      for (final (_, bits) in groups[depth]) {
        if (--budget < 0) return false;
        if (bits & mask == 0 && solve(depth + 1, mask | bits)) return true;
      }
      return false;
    }

    for (final (m, bits) in groups.first) {
      if (solve(1, bits)) {
        hints++;
        return m;
      }
    }
    return null;
  }

  String encode() => jsonEncode({
    'v': 1,
    'level': level.id,
    'moves': moves,
    'hints': hints,
    'ms': elapsed,
    'history': [
      for (final m in _history) [m.id, m.row, m.col, m.turn],
    ],
  });
  factory Session.restore(Level level, String data) {
    final s = Session(level);
    if (jsonDecode(data)
        case {
          'v': 1,
          'level': String id,
          'history': List history,
          'moves': int count,
          'hints': int hints,
          'ms': int ms,
        }
        when id == level.id &&
            count >= history.length &&
            hints >= 0 &&
            ms >= 0) {
      for (final item in history) {
        if (item case [int id, int row, int col, int turn]
            when s.place((id: id, row: row, col: col, turn: turn))) {
          continue;
        }
        throw const FormatException('Invalid move');
      }
      s.moves = count;
      s.hints = hints;
      s._base = ms;
      s._clock.reset();
      return s;
    }
    throw const FormatException('Invalid game save');
  }
}
