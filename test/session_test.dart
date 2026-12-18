import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pack/game/engine/session.dart';
import 'package:pocket_pack/models/level.dart';

Move move(int id, int row, int col, [int turn = 0]) =>
    (id: id, row: row, col: col, turn: turn);
void main() {
  final level = Level.parse(
    File('assets/levels/travel_001.json').readAsStringSync(),
  );
  late Session s;
  setUp(() => s = Session(level));
  test('Blocked, boundary, overlap and repeated drops are atomic', () {
    expect(s.place(move(0, 0, 0)), isTrue);
    final before = s.board;
    for (final m in [
      move(0, 0, 0),
      move(0, -1, 0),
      move(0, 5, 0),
      move(0, 0, 3),
      move(3, 0, 2),
      move(4, 3, 4),
      move(5, 0, 3, 1),
    ]) {
      expect(s.place(m), isFalse);
    }
    expect(s.board, before);
    expect(s.moves, 1);
    expect(s.board[0][5], -1);
    expect(s.place(move(0, 0, 1)), isTrue);
    expect(s.undo(), isTrue);
    expect(s.board, before);
    expect(s.undo(), isTrue);
    expect(s.canUndo, isFalse);
    expect(s.moves, 2);
  });
  test('Rotation normalizes masks and honors restrictions', () {
    expect(weekend.map((p) => p.poses.length), [2, 4, 4, 1, 2, 1]);
    expect(weekend[2].poses[1], [(0, 0), (0, 1), (0, 2), (1, 0), (2, 0)]);
    s.place(move(2, 1, 1));
    final before = s.board;
    for (int i = 0; i < 4; i++) {
      expect(s.rotate(2), isTrue);
    }
    expect(s.board, before);
    expect(s.place(move(5, 2, 5)), isTrue);
    expect(s.rotate(5), isFalse);
  });
  test('Zones and compartment boundaries apply to every occupied cell', () {
    final restricted = Session(
      level,
      objects: [
        Piece(
          'Pair',
          ['##'],
          zone: {(0, 0), (0, 1), (0, 2)},
          compartments: [
            {(0, 0), (0, 1)},
            {(0, 2), (0, 3)},
          ],
        ),
      ],
    );
    expect(restricted.fits(move(0, 0, 0)), isTrue);
    expect(restricted.fits(move(0, 0, 1)), isFalse);
    expect(restricted.fits(move(0, 0, 2)), isFalse);
  });
  test('Pause, recovery, undo, restart, invalid save', () {
    s.place(move(0, 0, 0));
    s.pause();
    expect(s.place(move(5, 2, 5)), isFalse);
    expect(s.undo(), isFalse);
    s.resume();
    expect(s.rotate(0), isTrue);
    final copy = Session.restore(level, s.encode());
    expect(copy.board, s.board);
    expect(copy.undo(), isTrue);
    expect(copy.placed[0], move(0, 0, 0));
    copy.restart();
    expect(copy.moves, 0);
    expect(copy.placed, isEmpty);
    expect(
      () => Session.restore(
        level,
        s.encode().replaceFirst('[0,0,0,0]', '[0,7,0,0]'),
      ),
      throwsFormatException,
    );
  });
  test('Verified hints complete the fixture and scoring survives replay', () {
    final clean = Session(level);
    expect(s.hint(budget: 0), isNull);
    expect(s.hints, 0);
    for (int i = 0; i < weekend.length; i++) {
      final m = s.hint()!;
      expect(s.place(m), isTrue);
      expect(clean.place(m), isTrue);
    }
    expect(s.status, Status.completed);
    expect(s.stars, 1);
    expect(clean.stars, 3);
    expect(s.undo(), isFalse);
    expect(s.place(move(0, 0, 0)), isFalse);
    expect(Session.restore(level, clean.encode()).stars, 3);
  });
}
