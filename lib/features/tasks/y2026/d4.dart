import 'package:advent_of_code/features/part/part_implementation.dart';
import 'package:advent_of_code/features/part/part_input.dart';
import 'package:advent_of_code/features/part/part_output.dart';
import 'package:advent_of_code/features/years/models/advent_structure.dart';
import 'package:characters/characters.dart';
import 'package:collection/collection.dart';
import 'package:more/collection.dart';

typedef _I = ListInput<Characters>;
typedef _O = NumericOutput<int>;

class const Y2026D4() extends DayData<_I> {
  this : super(2026, 4, parts: const {1: _P1(), 2: _P2()});

  @override
  _I parseInput(String rawData) =>
      .new(rawData.split('\n').map((l) => l.characters).toList());
}

class const _P1() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) => .new(inputData.values.map(_process).sum);
}

class const _P2() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) =>
      .new(_process(inputData.values.join().characters));
}

int _process(Characters barcode) =>
    1
        .to(barcode.length)
        .map(
          (chunk) =>
              0
                  .to(chunk)
                  .every(
                    (i) =>
                        barcode
                            .skip(i)
                            .chunked(chunk)
                            .map((e) => e.first)
                            .whereNot((e) => e == '?')
                            .toSet()
                            .length <=
                        1,
                  )
              ? chunk
              : null,
        )
        .nonNulls
        .firstOrNull ??
    barcode.length;
