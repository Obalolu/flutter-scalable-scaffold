import 'dart:io';

import 'package:scalable_scaffold/src/options.dart';
import 'package:scalable_scaffold/src/templates.dart';
import 'package:test/test.dart';

void main() {
  test('choose keeps what applies', () {
    const text = 'a\n// #if x\nb\n// #if !y\nc\n// #endif\n// #endif\nd';
    expect(choose(text, {'x'}), 'a\nb\nc\nd');
    expect(choose(text, {'x', 'y'}), 'a\nb\nd');
    expect(choose(text, {}), 'a\nd');
    expect(() => choose('// #if x', {}), throwsStateError);
    expect(() => choose('// #endif', {}), throwsStateError);
  });

  // Fast check over every combination. Whether they compile is checked by
  // tool/try_all.sh, which makes real apps.
  test('every combination fills in completely', () {
    final files = [
      for (final f in Directory('templates').listSync(recursive: true).whereType<File>())
        if (!f.path.endsWith('.DS_Store')) f,
    ];
    for (final state in ['bloc', 'riverpod']) {
      for (final backend in [
        ...['custom', 'firebase', 'supabase', 'custom+firebase', 'custom+supabase', 'none'],
      ]) {
        for (final auth in {'none', ...backend.split('+')}) {
          final options = Options.parse([
            ...['create', '--name', 'my_shop', '--org', 'com.me', '--feature', 'user_orders'],
            ...['--state', state, '--backend', backend, '--auth', auth, '--dir', '/nowhere'],
          ]);
          for (final file in files) {
            final text = fill(
              choose(file.readAsStringSync(), options.flags),
              options,
              material: 'package:flutter/material.dart',
              flutter: '1.2.3',
            );
            expect(
              text,
              isNot(matches(RegExp(r'#if|#endif|SCAFFOLD|SAMPLE|scaffold_app|\u0000|Sample[A-Z]'))),
              reason: '${file.path} with $state, $backend, $auth',
            );
          }
        }
      }
    }
  });
}
