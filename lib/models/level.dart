import 'dart:convert';

/// Board metadata only. Object definitions arrive with the gameplay engine.
class Level {
  final String id, title;
  final int rows, columns;
  final Set<(int, int)> blocked;
  Level._(this.id, this.title, this.rows, this.columns, this.blocked);

  factory Level.parse(String source) {
    if (jsonDecode(source)
        case {
          'schemaVersion': 1,
          'id': String id,
          'title': String title,
          'board': {
            'rows': int rows,
            'columns': int columns,
            'blockedCells': List cells,
          },
        }
        when rows > 0 && columns > 0 && id.isNotEmpty && title.isNotEmpty) {
      final blocked = <(int, int)>{};
      for (final cell in cells) {
        if (cell case [int r, int c]
            when r >= 0 &&
                c >= 0 &&
                r < rows &&
                c < columns &&
                blocked.add((r, c))) {
          continue;
        }
        throw const FormatException('Invalid or duplicate blocked cell');
      }
      return Level._(id, title, rows, columns, Set.unmodifiable(blocked));
    }
    throw const FormatException('Invalid board metadata');
  }
}
