import 'dart:io';

import 'package:scalable_scaffold/src/build.dart';
import 'package:scalable_scaffold/src/options.dart';
import 'package:scalable_scaffold/src/problem.dart';
import 'package:scalable_scaffold/src/questions.dart';

Future<void> main(List<String> args) async {
  if (args.contains('--help') || args.contains('-h')) {
    stdout.write(help);
    return;
  }
  try {
    final bare = args.isEmpty || args.length == 1 && args.first == 'create';
    if (bare && !stdin.hasTerminal) {
      stdout.write(help);
      exitCode = 64;
      return;
    }
    await build(Options.parse(bare ? ask() : args));
  } on Problem catch (e) {
    stderr.writeln('\n${e.message}');
    exitCode = 1;
  }
}
