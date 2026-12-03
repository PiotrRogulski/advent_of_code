import 'package:advent_of_code/common/utils/matrix.dart';
import 'package:advent_of_code/features/part/part_implementation.dart';
import 'package:advent_of_code/features/part/part_input.dart';
import 'package:advent_of_code/features/part/part_output.dart';
import 'package:advent_of_code/features/years/models/advent_structure.dart';
import 'package:collection/collection.dart';
import 'package:more/collection.dart';

typedef _I = MatrixInput<String>;
typedef _O = NumericOutput<int>;

class const Y2026D3() extends DayData<_I> {
  this : super(2026, 3, parts: const {1: _P1(), 2: _P2()});

  @override
  _I parseInput(String rawData) =>
      .new(rawData.split('\n').map((l) => l.split('')).toList());
}

class const _P1() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) => _solve(inputData.matrix, withRotation: false);
}

class const _P2() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) => _solve(inputData.matrix, withRotation: true);
}

_O _solve(Matrix<String> m, {required bool withRotation}) => .new(
  m.cells.where((c) => c.value == '#').map((c) {
    final MatrixIndex(:row, :column) = c.index;

    int check(int i, int j) {
      bool isTree(int dr, int dc) => m.maybeAt(row + dr, column + dc) == '#';
      return isTree(j, i) && isTree(i, -j) && isTree(i + j, i - j) ? 1 : 0;
    }

    return 1.to(m.columnCount - column).map((i) {
      return withRotation
          ? 0.to(m.rowCount - row).map((j) => check(i, j)).sum
          : check(i, 0);
    }).sum;
  }).sum,
);
