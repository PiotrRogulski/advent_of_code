import 'dart:math';

import 'package:advent_of_code/common/extensions.dart';
import 'package:advent_of_code/features/part/part_implementation.dart';
import 'package:advent_of_code/features/part/part_input.dart';
import 'package:advent_of_code/features/part/part_output.dart';
import 'package:advent_of_code/features/years/models/advent_structure.dart';
import 'package:characters/characters.dart';
import 'package:equatable/equatable.dart';
import 'package:more/collection.dart';

typedef _I = ObjectInput<_Input>;
typedef _O = StringOutput;

class const _Input({
  required final String seed,
  required final int start,
  required final int length,
}) with Equatable {
  @override
  List<Object?> get props => [seed, start, length];
}

class const Y2026D8() extends DayData<_I> {
  this : super(2026, 8, parts: const {1: _P1(), 2: _P2()});

  static final _regex = RegExp(
    r'Seed: (?<seed>\w+)\nPassword start: (?<start>\d+)\nPassword length: (?<length>\d+)',
  );

  @override
  _I parseInput(String rawData) => .new(
    _regex
        .firstMatch(rawData)!
        .apply(
          (m) => .new(
            seed: m.namedGroup('seed')!,
            start: .parse(m.namedGroup('start')!),
            length: .parse(m.namedGroup('length')!),
          ),
        ),
  );
}

class const _P1() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) {
    final e = inputData.value;
    final targetLength = e.start + e.length;

    final password = StringBuffer(e.seed);
    for (var step = 1; password.length < targetLength; step++) {
      password.write(
        password
            .toString()
            .substring(step - 1, 2 * step - 1)
            .characters
            .toList()
            .reversed
            .join(),
      );
    }

    return .new(password.toString().substring(e.start - 1, targetLength - 1));
  }
}

class const _P2() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) {
    final e = inputData.value;
    final seed = e.seed.characters.toList();
    final start = e.start + 100_000_000_000_000;

    final requiredLength =
        ((sqrt(1 + 8 * (start + e.length - seed.length)) - 1) / 2).floor() + 1;
    final startIndex = seed.length + requiredLength * (requiredLength - 1) ~/ 2;

    final expansionCount =
        ((sqrt(1 + 8 * (2 * requiredLength - seed.length)) - 1) / 2).ceil();

    for (final i in 0.to(expansionCount)) {
      seed.addAll(seed.sublist(i, 2 * i + 1).reversed);
    }

    final slice = seed
        .sublist(requiredLength - 1, 2 * requiredLength - 1)
        .reversed
        .toList();

    return .new(
      slice
          .sublist(start - startIndex - 1, start - startIndex - 1 + e.length)
          .join(),
    );
  }
}
