import 'dart:io';

import 'package:z3/z3.dart';

void setupZ3() {
  if (Platform.isMacOS) {
    libz3Override = .codeAsset('package:advent_of_code/z3');
  }
}
