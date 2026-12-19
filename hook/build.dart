import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';

Future<void> main(List<String> args) async {
  await build(args, (input, output) async {
    if (input.config.buildCodeAssets) {
      if (lookupZ3(input) case final z3?) {
        output.assets.code.add(
          .new(
            package: 'advent_of_code',
            name: 'z3',
            linkMode: DynamicLoadingBundled(),
            file: z3,
          ),
        );
      }
    }
  });
}

Uri? lookupZ3(BuildInput input) {
  switch (input.config.code.targetOS) {
    case .macOS:
      final z3Prefix = Process.runSync('brew', [
        '--prefix',
        'z3',
      ]).stdout.toString().trim();
      final z3File = File('$z3Prefix/lib/libz3.dylib');
      final target = input.outputDirectory.resolve('libz3.dylib');
      z3File.copySync(target.toFilePath());
      return target;
    default:
      return null;
  }
}
