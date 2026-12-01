import 'package:advent_of_code/common/extensions.dart';
import 'package:advent_of_code/features/part/part_implementation.dart';
import 'package:advent_of_code/features/part/part_input.dart';
import 'package:advent_of_code/features/part/part_output.dart';
import 'package:advent_of_code/features/years/models/advent_structure.dart';
import 'package:collection/collection.dart';
import 'package:more/collection.dart';

typedef _I = ListInput<int>;
typedef _O = NumericOutput<int>;

class const Y2026D1() extends DayData<_I> {
  this : super(2026, 1, parts: const {1: _P1(), 2: _P2()});

  @override
  _I parseInput(String rawData) =>
      .new(rawData.split('\n').map(int.parse).toList());
}

class const _P1() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) => .new(
    inputData.values
        .toMultiset()
        .entrySet
        .sortedBy((e) => e.value)
        .reversed
        .take(3)
        .map((e) => e.key)
        .product,
  );
}

class const _P2() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) => .new(
    inputData.values
        .toMultiset()
        .entrySet
        .sortedBy((e) => e.value)
        .take(3)
        .map((e) => e.key)
        .product,
  );
}
