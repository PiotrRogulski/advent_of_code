import 'package:advent_of_code/common/extensions.dart';
import 'package:advent_of_code/features/part/part_implementation.dart';
import 'package:advent_of_code/features/part/part_input.dart';
import 'package:advent_of_code/features/part/part_output.dart';
import 'package:advent_of_code/features/years/models/advent_structure.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

typedef _I = ListInput<_Button>;
typedef _O = NumericOutput<int>;

class const Y2026D5() extends DayData<_I> {
  this : super(2026, 5, parts: const {1: _P1(), 2: _P2()});

  @override
  _I parseInput(String rawData) =>
      .new(rawData.split(' ').map(_Button.parse).toList());
}

class const _P1() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) => _pressButtons(inputData.values, limit: 3);
}

class const _P2() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) => _pressButtons(inputData.values);
}

_O _pressButtons(List<_Button> buttons, {int? limit}) {
  var allNumbers = {0};
  var newNumbers = {0};

  var press = 0;
  while (limit == null || press < limit) {
    press++;
    newNumbers = newNumbers
        .expand(
          (n) => buttons.map((b) => _press(b, n, limitDigits: limit == null)),
        )
        .toSet()
        .difference(allNumbers);
    if (newNumbers.isEmpty) {
      break;
    }
    allNumbers = allNumbers.union(newNumbers);
  }

  return .new(allNumbers.sum);
}

int _press(_Button button, int n, {bool limitDigits = false}) =>
    switch (button) {
      _Append(:final digit) => n * 10 + digit,
      _Multiply(:final value) => n * value,
      _Divide(:final value) => n ~/ value,
      _Replace(:final from, :final to) => int.parse(
        n.toString().replaceAll(from.toString(), to.toString()),
      ),
      _Oct() => int.parse(n.toRadixString(8)),
      _Bksp() => n ~/ 10,
    }.apply((newN) => limitDigits && newN > 9999 ? n : newN);

sealed class const _Button() with Equatable {
  factory parse(String raw) => regex
      .firstMatch(raw)!
      .apply(
        (m) =>
            m.namedGroup('append')?.apply((g) => _Append(.parse(g))) ??
            m
                .namedGroup('mult')
                ?.apply((g) => _Multiply(.parse(m.group(3)!))) ??
            m.namedGroup('div')?.apply((g) => _Divide(.parse(m.group(5)!))) ??
            m
                .namedGroup('repl')
                ?.apply(
                  (g) => _Replace(.parse(m.group(7)!), .parse(m.group(8)!)),
                ) ??
            m.namedGroup('oct')?.apply((g) => const _Oct()) ??
            m.namedGroup('bksp')?.apply((g) => const _Bksp()) ??
            (throw ArgumentError.value(raw, 'raw', 'Invalid button format')),
      );

  static final regex = RegExp(
    r'^\[(?:(?<append>\d+)|(?<mult>\*(\d+))|(?<div>/(\d+))|(?<repl>(\d+)->(\d+))|(?<oct>oct)|(?<bksp>bksp))]$',
  );
}

class const _Append(final int digit) extends _Button {
  @override
  List<Object?> get props => [digit];
}

class const _Multiply(final int value) extends _Button {
  @override
  List<Object?> get props => [value];
}

class const _Divide(final int value) extends _Button {
  @override
  List<Object?> get props => [value];
}

class const _Replace(final int from, final int to) extends _Button {
  @override
  List<Object?> get props => [from, to];
}

class const _Oct() extends _Button {
  @override
  List<Object?> get props => [];
}

class const _Bksp() extends _Button {
  @override
  List<Object?> get props => [];
}
