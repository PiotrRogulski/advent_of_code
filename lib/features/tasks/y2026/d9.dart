import 'package:advent_of_code/common/utils/matrix.dart';
import 'package:advent_of_code/features/part/part_implementation.dart';
import 'package:advent_of_code/features/part/part_input.dart';
import 'package:advent_of_code/features/part/part_output.dart';
import 'package:advent_of_code/features/years/models/advent_structure.dart';
import 'package:characters/characters.dart';
import 'package:collection/collection.dart';
import 'package:more/graph.dart';

typedef _I = MatrixInput<_Tile>;
typedef _O = NumericOutput<int>;

enum _Tile(
  final String inputChar,
  final String displayChar, {
  final bool toLeft = false,
  final bool toRight = false,
  final bool toAbove = false,
  final bool toBelow = false,
  final int? cost,
}) {
  obstruction('#', '█'),
  damaged('.', '·', toLeft: true, toRight: true, toAbove: true, toBelow: true),
  vertical('|', '│', toAbove: true, toBelow: true, cost: 2),
  horizontal('-', '─', toLeft: true, toRight: true, cost: 3),
  cornerBelowRight('F', '┌', toBelow: true, toRight: true, cost: 5),
  cornerBelowLeft('7', '┐', toBelow: true, toLeft: true, cost: 7),
  cornerAboveRight('L', '└', toAbove: true, toRight: true, cost: 11),
  cornerAboveLeft('J', '┘', toAbove: true, toLeft: true, cost: 13);

  factory parse(String char) => values.firstWhere((e) => e.inputChar == char);

  bool connects(_Direction direction) => switch (direction) {
    .up => toAbove,
    .down => toBelow,
    .left => toLeft,
    .right => toRight,
  };

  bool fits(_Tile neighbor, _Direction direction) =>
      connects(direction) == neighbor.connects(direction.opposite);

  @override
  String toString() => displayChar;
}

class const Y2026D9() extends DayData<_I> {
  this : super(2026, 9, parts: const {1: _P1(), 2: _P2()});

  @override
  _I parseInput(String rawData) => .new(
    rawData
        .split('\n')
        .map((l) => l.characters.map(_Tile.parse).toList())
        .toList(),
    dense: true,
  );
}

class const _P1() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) {
    final m = inputData.matrix.copy();

    var anyChanged = false;
    do {
      anyChanged = false;
      for (final c in m.cells.where((c) => c.value == .damaged)) {
        final above = m.maybeAtIndex(c.index + .up) ?? .obstruction;
        final below = m.maybeAtIndex(c.index + .down) ?? .obstruction;
        final left = m.maybeAtIndex(c.index + .left) ?? .obstruction;
        final right = m.maybeAtIndex(c.index + .right) ?? .obstruction;

        final candidates = _Tile.values
            .where(
              (tile) =>
                  tile != .obstruction &&
                  tile != .damaged &&
                  (above == .damaged || tile.toAbove == above.toBelow) &&
                  (below == .damaged || tile.toBelow == below.toAbove) &&
                  (left == .damaged || tile.toLeft == left.toRight) &&
                  (right == .damaged || tile.toRight == right.toLeft),
            )
            .toList();

        if (candidates case [final newTile]) {
          m.setIndex(c.index, newTile);
          anyChanged = true;
        }
      }
    } while (anyChanged);

    return .new(_score(m));
  }
}

class const _P2() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) {
    final traceTiles = _Tile.values.where((tile) => tile.cost != null);

    final candidates = inputData.matrix.map(
      (tile) => tile == .damaged ? [...traceTiles] : [tile],
    );
    return .new(
      _score(
        _findLoop(candidates, candidates.indexes)!.map((tiles) => tiles.single),
      ),
    );
  }
}

enum _Direction(final MatrixIndexDelta delta) {
  up(.up),
  down(.down),
  left(.left),
  right(.right);

  _Direction get opposite => switch (this) {
    up => down,
    down => up,
    left => right,
    right => left,
  };
}

typedef _Candidates = Matrix<List<_Tile>>;

int _score(Matrix<_Tile> grid) => grid.cells
    .map((c) => (c.value.cost ?? 0) * (1 + c.index.row + c.index.column * 1000))
    .sum;

_Candidates? _findLoop(
  _Candidates candidates,
  Iterable<MatrixIndex> changedCells,
) {
  if (!_prune(candidates, changedCells) || !_isConnected(candidates)) {
    return null;
  }

  final undecided = minBy(
    candidates.cells.where((cell) => cell.value.length > 1),
    (cell) => cell.value.length,
  );
  if (undecided == null) {
    return candidates;
  }

  return undecided.value
      .map(
        (tile) => _findLoop(
          candidates.map((tiles) => [...tiles])
            ..setIndex(undecided.index, [tile]),
          [undecided.index],
        ),
      )
      .nonNulls
      .firstOrNull;
}

bool _prune(_Candidates candidates, Iterable<MatrixIndex> changedCells) {
  final pending = [...changedCells];
  while (pending.isNotEmpty) {
    for (final index in candidates.orthogonalNeighbors(pending.removeLast())) {
      final tiles = candidates.atIndex(index);
      final previousCount = tiles.length;
      tiles.retainWhere(
        (tile) => _Direction.values.every(
          (direction) => candidates
              .neighborCandidates(index, direction)
              .any((neighbor) => tile.fits(neighbor, direction)),
        ),
      );
      if (tiles.isEmpty) {
        return false;
      }
      if (tiles.length < previousCount) {
        pending.add(index);
      }
    }
  }
  return true;
}

bool _isConnected(_Candidates candidates) {
  final traceCells = candidates.indexes
      .whereNot(
        (index) => candidates.atIndex(index).contains(_Tile.obstruction),
      )
      .toList();
  final reachable = BreadthFirstIterable(
    [traceCells.first],
    successorsOf: (index) => _Direction.values
        .where(
          (direction) =>
              candidates.atIndex(index).any((tile) => tile.connects(direction)),
        )
        .map((direction) => index + direction.delta),
  );
  return reachable.length == traceCells.length;
}

extension on _Candidates {
  List<_Tile> neighborCandidates(MatrixIndex index, _Direction direction) =>
      maybeAtIndex(index + direction.delta) ?? const [.obstruction];

  Iterable<MatrixIndex> orthogonalNeighbors(MatrixIndex index) => _Direction
      .values
      .map((direction) => index + direction.delta)
      .where(isIndexInBounds);
}
