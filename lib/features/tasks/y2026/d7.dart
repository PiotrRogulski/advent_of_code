import 'package:advent_of_code/common/extensions.dart';
import 'package:advent_of_code/common/utils/z3_setup.dart';
import 'package:advent_of_code/features/part/part_implementation.dart';
import 'package:advent_of_code/features/part/part_input.dart';
import 'package:advent_of_code/features/part/part_output.dart';
import 'package:advent_of_code/features/years/models/advent_structure.dart';
import 'package:equatable/equatable.dart';
import 'package:more/more.dart';
import 'package:z3/z3.dart';

typedef _I = ListInput<_Instruction>;
typedef _O = StringOutput;

class const Y2026D7() extends DayData<_I> {
  this : super(2026, 7, parts: const {1: _P1(), 2: _P2()});

  @override
  _I parseInput(String rawData) =>
      .new(rawData.split('\n').map(_Instruction.parse).toList());
}

class const _P1() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) {
    final pos = <String, (int, int) Function()>{};
    for (final e in inputData.values) {
      pos[e.label] = () => switch (e) {
        _Position(:final x, :final y) => (x, y),
        _Relative(:final dx, :final dy, :final from) => pos[from]!() + (dx, dy),
        _Between(:final fromA, :final fromB) =>
          (pos[fromA]!() + pos[fromB]!()) ~/ 2,
      };
    }

    return .new(pos['SHOVEL']!().toList().join(','));
  }
}

class const _P2() extends PartImplementation<_I, _O> {
  this : super(completed: true);

  @override
  _O runInternal(_I inputData) {
    setupZ3();

    final sol = solver();
    (ConstVar, ConstVar) coords(String label) =>
        (constVar('x_$label', realSort), constVar('y_$label', realSort));

    for (final e in inputData.values) {
      final (eX, eY) = coords(e.label);

      switch (e) {
        case _Position(:final x, :final y):
          sol
            ..add(eX.eq(x))
            ..add(eY.eq(y));
        case _Relative(:final dx, :final dy, :final from):
          final (fromX, fromY) = coords(from);
          sol
            ..add(eX.eq(fromX + dx))
            ..add(eY.eq(fromY + dy));
        case _Between(:final fromA, :final fromB):
          final (aX, aY) = coords(fromA);
          final (bX, bY) = coords(fromB);
          sol
            ..add((eX * 2).eq(aX + bX))
            ..add((eY * 2).eq(aY + bY));
      }
    }

    sol.check();
    final (xX, xY) = coords('X');
    return .new(sol.getModel().apply((m) => '${m.eval(xX)},${m.eval(xY)}'));
  }
}

sealed class const _Instruction(final String label) with Equatable {
  factory parse(String raw) => _regex
      .firstMatch(raw)!
      .apply(
        (m) => (m.namedGroup('position') != null)
            ? _Position(m.namedGroup('label')!, .parse(m[3]!), .parse(m[4]!))
            : m.namedGroup('relative') != null
            ? _Relative(
                m.namedGroup('label')!,
                .parse(m[6]!),
                .parse(m[7]!),
                m[8]!,
              )
            : m.namedGroup('between') != null
            ? _Between(m.namedGroup('label')!, m[10]!, m[11]!)
            : null,
      )!;

  static final _regex = RegExp(
    r'^(?<label>\w+) is (?:(?<position>at ([+-]?\d+),([+-]?\d+))|(?<relative>([+-]?\d+),([+-]?\d+) from (\w+))|(?<between>between (\w+) and (\w+)))$',
  );
}

final class const _Position(super.label, final int x, final int y)
    extends _Instruction {
  @override
  List<Object?> get props => [label, x, y];
}

final class const _Relative(
  super.label,
  final int dx,
  final int dy,
  final String from,
) extends _Instruction {
  @override
  List<Object?> get props => [label, dx, dy, from];
}

final class const _Between(super.label, final String fromA, final String fromB)
    extends _Instruction {
  @override
  List<Object?> get props => [label, fromA, fromB];
}

extension on (int, int) {
  (int, int) operator +((int, int) other) => ($1 + other.$1, $2 + other.$2);
  (int, int) operator ~/(int value) => ($1 ~/ value, $2 ~/ value);
}
