import 'package:advent_of_code/common/extensions.dart';
import 'package:advent_of_code/common/utils/matrix.dart';
import 'package:advent_of_code/features/part/part_implementation.dart';
import 'package:advent_of_code/features/part/part_input.dart';
import 'package:advent_of_code/features/part/part_output.dart';
import 'package:advent_of_code/features/years/models/advent_structure.dart';
import 'package:characters/characters.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:more/graph.dart';

typedef _I = ListInput<List<Matrix<_Tile>>>;
typedef _O = NumericOutput<int>;

enum _Tile(final String inputChar, final String displayChar) {
  path('.', '.'),
  crystal('#', '#'),
  robot('@', '@'),
  shelter('S', 'S');

  factory parse(String char) => values.firstWhere((e) => e.inputChar == char);

  @override
  String toString() => displayChar;
}

class const Y2026D10() extends DayData<_I> {
  this : super(2026, 10, parts: const {1: _P1(), 2: _P2()});

  @override
  _I parseInput(String rawData) => .new(
    rawData
        .split('\n\n')
        .map((block) => block.split('\n'))
        .map(
          (lines) => List.generate(
            (lines.first.length - 1) ~/ (lines.length - 1),
            (i) => Matrix.fromList(
              lines
                  .map(
                    (e) => e.characters
                        .skip(i * (lines.length - 1))
                        .take(lines.length),
                  )
                  .toList()
                  .map((l) => l.map(_Tile.parse).toList())
                  .toList(),
            ),
          ),
        )
        .toList(),
  );
}

class const _P1() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) => .new(
    inputData.values
        .map(
          (group) => group
              .map(
                (m) => m.cells
                    .whereNot((c) => c.value == .crystal)
                    .expand(
                      (c) => _moves
                          .map((d) => (c.index, c.index + d))
                          .where(
                            (e) =>
                                m.isIndexInBounds(e.$2) &&
                                m.atIndex(e.$2) != .crystal,
                          ),
                    )
                    .fold(
                      Graph<MatrixIndex, void>(isDirected: false),
                      (g, e) => g..addEdge(e.$1, e.$2),
                    )
                    .shortestPath(
                      m.cells.firstWhere((c) => c.value == .robot).index,
                      m.cells.firstWhere((c) => c.value == .shelter).index,
                    )!
                    .cost,
              )
              .sum,
        )
        .product
        .toInt(),
  );
}

class const _P2() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) => .new(
    inputData.values
        .map((group) {
          final distances = group
              .map(
                (m) => {
                  for (final path in dijkstraSearch(
                    startVertices: [m.indexOf(.shelter)],
                    targetPredicate: (_) => true,
                    successorsOf: (i) => _moves.map((d) => m.move(i, d)),
                  ))
                    path.target: path.cost,
                },
              )
              .toList();
          num estimate(_State s) =>
              s.positions.indexed.map((e) => distances[e.$1][e.$2]!).max;

          return aStarSearch<_State>(
            startVertices: [.new(group.map((m) => m.indexOf(.robot)).toList())],
            targetPredicate: (s) => estimate(s) == 0,
            successorsOf: (s) => _moves.map(
              (d) => .new(
                s.positions.mapIndexed((i, p) => group[i].move(p, d)).toList(),
              ),
            ),
            costEstimate: estimate,
          ).first.cost;
        })
        .product
        .toInt(),
  );
}

const _moves = <MatrixIndexDelta>[.up, .down, .left, .right];

extension on Matrix<_Tile> {
  MatrixIndex move(MatrixIndex from, MatrixIndexDelta d) =>
      switch (maybeAtIndex(from + d)) {
        null || .crystal => from,
        _ => from + d,
      };
}

class const _State(final List<MatrixIndex> positions) with Equatable {
  @override
  List<Object?> get props => positions;
}
