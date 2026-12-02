import 'package:advent_of_code/common/extensions.dart';
import 'package:advent_of_code/features/part/part_implementation.dart';
import 'package:advent_of_code/features/part/part_input.dart';
import 'package:advent_of_code/features/part/part_output.dart';
import 'package:advent_of_code/features/years/models/advent_structure.dart';
import 'package:characters/characters.dart';
import 'package:collection/collection.dart';

typedef _I = ListInput<String>;
typedef _O = NumericOutput<int>;

class const Y2026D2() extends DayData<_I> {
  this : super(2026, 2, parts: const {1: _P1(), 2: _P2()});

  @override
  _I parseInput(String rawData) => .new(rawData.characters.toList());
}

class const _P1() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) => _solve(inputData.values);
}

class const _P2() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) => _solve(
    inputData.values.sortedBy((e) => -e.index.apply((i) => i == 0 ? 6 : i)),
  );
}

_O _solve(List<String> moves) {
  var steps = 0;
  for (final i in moves.map((e) => e.index)) {
    final curr = steps % 6;
    if (curr == i) {
      steps += 6;
    } else {
      steps += (i + 6 - curr) % 6;
    }
  }
  return .new(steps);
}

extension on String {
  int get index => 'roygbv'.indexOf(this);
}
