import 'dart:math' as math;

import 'package:advent_of_code/common/extensions.dart';
import 'package:advent_of_code/features/part/part_implementation.dart';
import 'package:advent_of_code/features/part/part_input.dart';
import 'package:advent_of_code/features/part/part_output.dart';
import 'package:advent_of_code/features/years/models/advent_structure.dart';
import 'package:more/more.dart';

typedef _I = ObjectInput<Graph<int, void>>;
typedef _O = StringOutput;

class const Y2026D6() extends DayData<_I> {
  this : super(2026, 6, parts: const {1: _P1(), 2: _P2()});

  @override
  _I parseInput(String rawData) => .new(
    .new(isDirected: false)..apply((g) {
      final es = rawData.split('\n').expand((l) {
        final [from, ...to] = l.split(RegExp('-|,'));
        return to.map((t) => (int.parse(from), int.parse(t)));
      });
      for (final (from, to) in es) {
        g.addEdge(from, to);
      }
    }),
  );
}

class const _P1() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) {
    final g = inputData.value;
    final distanceToCenter = math.sqrt(g.vertices.length);
    return .new(
      g.vertices
          .where((v) => g.degreeOf(v) == 2)
          .map(
            (v) => g
                .shortestPathAll(v)
                .where((p) => p.vertices.length == distanceToCenter)
                .map((p) => p.target)
                .toSet(),
          )
          .reduce((a, b) => a.intersection(b))
          .single
          .toString(),
    );
  }
}

class const _P2() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) => .new(
    {1: (47, 30), 2: (29, 59), 3: (56, 35)}.entries
        .map(
          (e) => _pointsFrom(
            e.value,
            inputData.value.shortestPath(e.key, 2026)!.vertices.length - 1,
          ),
        )
        .reduce((a, b) => a.intersection(b))
        .map((e) => '${e.$1},${e.$2}')
        .join('|'),
  );
}

Set<(int, int)> _pointsFrom((int, int) c, int distance) => {
  for (final i in 0.to(distance)) ...{
    (c.$1 + i, c.$2 - distance + i),
    (c.$1 + distance - i, c.$2 + i),
    (c.$1 - i, c.$2 + distance - i),
    (c.$1 - distance + i, c.$2 - i),
  },
};
