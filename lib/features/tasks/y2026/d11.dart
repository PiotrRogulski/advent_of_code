import 'dart:math';

import 'package:advent_of_code/common/extensions.dart';
import 'package:advent_of_code/features/part/part_implementation.dart';
import 'package:advent_of_code/features/part/part_input.dart';
import 'package:advent_of_code/features/part/part_output.dart';
import 'package:advent_of_code/features/years/models/advent_structure.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

typedef _I = ListInput<_Instruction>;
typedef _O = NumericOutput<int>;

class const Y2026D11() extends DayData<_I> {
  this : super(2026, 11, parts: const {1: _P1(), 2: _P2()});

  static final _regex = RegExp(
    r'^acc = (?:(?<add>acc \+ (?<value>-?\d+))|(?<sub>(?<value>-?\d+) - acc))(?<cond> if acc (?<op>[<>]) (?<other>-?\d+))?$',
  );

  @override
  _I parseInput(String rawData) => .new(
    rawData
        .split('\n')
        .map(
          (l) => _regex
              .firstMatch(l)!
              .apply<_Instruction>(
                (m) =>
                    m
                        .namedGroup('add')
                        ?.apply(
                          (_) => _Add(
                            .parse(m.namedGroup('value')!),
                            condition: switch (m.namedGroup('op')) {
                              '<' => _LessThan(.parse(m.namedGroup('other')!)),
                              '>' => _GreaterThan(
                                .parse(m.namedGroup('other')!),
                              ),
                              _ => null,
                            },
                          ),
                        ) ??
                    m
                        .namedGroup('sub')
                        ?.apply(
                          (_) => _Subtract(
                            .parse(m.namedGroup('value')!),
                            condition: switch (m.namedGroup('op')) {
                              '<' => _LessThan(.parse(m.namedGroup('other')!)),
                              '>' => _GreaterThan(
                                .parse(m.namedGroup('other')!),
                              ),
                              _ => null,
                            },
                          ),
                        ) ??
                    (throw ArgumentError.value(l, 'l', 'Invalid instruction')),
              ),
        )
        .toList(),
  );
}

class const _P1() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) => .new(
    inputData.values.fold(
      2026,
      (acc, inst) =>
          inst.condition?.evaluate(acc) ?? true ? inst.evaluate(acc) : acc,
    ),
  );
}

class const _P2() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) => .new(
    inputData.values.reversed
        .fold(
          [const _Range(2026, 2026)],
          (acc, inst) => _mergeRanges(
            acc.expand((range) => _previousRanges(range, inst)).toList(),
          ),
        )
        .map((range) => range.upper - range.lower + 1)
        .sum,
  );
}

List<_Range> _previousRanges(_Range range, _Instruction instruction) =>
    switch (instruction.condition) {
      _LessThan(:final value) => [
        ?range.applyInverse(instruction).withUpperBound(value - 1),
        ?range.withLowerBound(value),
      ],
      _GreaterThan(:final value) => [
        ?range.applyInverse(instruction).withLowerBound(value + 1),
        ?range.withUpperBound(value),
      ],
      null => [range.applyInverse(instruction)],
    };

List<_Range> _mergeRanges(List<_Range> ranges) {
  ranges.sortBy((e) => e.lower);

  final merged = <_Range>[];
  for (final range in ranges) {
    if (merged.isNotEmpty && range.lower <= merged.last.upper + 1) {
      final previous = merged.last;
      if (range.upper > previous.upper) {
        merged[merged.length - 1] = .new(previous.lower, range.upper);
      }
    } else {
      merged.add(range);
    }
  }
  return merged;
}

final class const _Range(final int lower, final int upper) {
  static _Range? tryFrom(int lower, int upper) =>
      lower > upper ? null : .new(lower, upper);

  _Range applyInverse(_Instruction instruction) => switch (instruction) {
    _Add(:final value) => .new(lower - value, upper - value),
    _Subtract(:final value) => .new(value - upper, value - lower),
  };

  _Range? withLowerBound(int bound) => tryFrom(max(bound, lower), upper);

  _Range? withUpperBound(int bound) => tryFrom(lower, min(bound, upper));
}

sealed class const _Instruction({final _Condition? condition}) with Equatable {
  int evaluate(int acc);
}

final class const _Add(final int value, {super.condition})
    extends _Instruction {
  @override
  List<Object?> get props => [value, condition];

  @override
  int evaluate(int acc) => acc + value;
}

final class const _Subtract(final int value, {super.condition})
    extends _Instruction {
  @override
  List<Object?> get props => [value, condition];

  @override
  int evaluate(int acc) => value - acc;
}

sealed class const _Condition() with Equatable {
  bool evaluate(int acc);
}

final class const _LessThan(final int value) extends _Condition {
  @override
  List<Object?> get props => [value];

  @override
  bool evaluate(int acc) => acc < value;
}

final class const _GreaterThan(final int value) extends _Condition {
  @override
  List<Object?> get props => [value];

  @override
  bool evaluate(int acc) => acc > value;
}
