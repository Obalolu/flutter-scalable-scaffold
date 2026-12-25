import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Keeps the folders honest. The reasons are in AGENTS.md.
void main() {
  final files = {
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>())
      if (file.path.endsWith('.dart') && !RegExp(r'\.(g|freezed)\.dart$|/gen/').hasMatch(file.path))
        file.path.replaceAll(r'\', '/'): file.readAsStringSync(),
  };

  /// Each import of each file, as a path under lib/ or a package name.
  Iterable<(String, String)> imports() sync* {
    for (final MapEntry(key: path, value: source) in files.entries) {
      for (final match in RegExp(
        r"^(?:import|export) '([^']+)'",
        multiLine: true,
      ).allMatches(source)) {
        final target = match[1]!;
        yield (
          path,
          target.startsWith('package:scaffold_app/')
              ? target.replaceFirst('package:scaffold_app/', 'lib/')
              : target.contains(':')
              ? target
              : Uri.parse(path).resolve(target).path,
        );
      }
    }
  }

  String? featureOf(String path) => RegExp('^lib/features/([^/]+)/').firstMatch(path)?[1];

  void expectNone(Iterable<String> problems) =>
      expect(problems, isEmpty, reason: problems.join('\n'));

  test('core and shared know nothing about features', () {
    expectNone([
      for (final (from, to) in imports())
        if (RegExp('^lib/(core|shared)/').hasMatch(from) &&
            RegExp('^lib/(features|app)/').hasMatch(to))
          '$from imports $to',
    ]);
  });

  test('features leave each other alone', () {
    expectNone([
      for (final (from, to) in imports())
        if (featureOf(from) case final mine?
            when to.startsWith('lib/app/') || (featureOf(to) ?? mine) != mine)
          '$from imports $to',
    ]);
  });

  final outside = RegExp(
    '^package:(dio|http|flutter_secure_storage|shared_preferences|cloud_|firebase_|supabase)',
  );

  test('domain has no widgets, network or storage', () {
    final widgets = RegExp(r'^package:(flutter/(material|widgets|cupertino)|material_ui)');
    expectNone([
      for (final (from, to) in imports())
        if (from.contains('/domain/') &&
            (outside.hasMatch(to) || widgets.hasMatch(to) || to.contains('/data/')))
          '$from imports $to',
    ]);
  });

  test('screens ask the domain, not the data', () {
    expectNone([
      for (final (from, to) in imports())
        if (from.contains('/presentation/') && (outside.hasMatch(to) || to.contains('/data/')))
          '$from imports $to',
    ]);
  });

  test('widgets are classes, and only the theme names colours', () {
    expectNone([
      for (final MapEntry(key: path, value: source) in files.entries) ...[
        for (final match in RegExp(
          r'^\s*(?:static )?Widget\??\s+(?!build\b|get\b)(\w+)\s*\(',
          multiLine: true,
        ).allMatches(source))
          '$path: ${match[1]}() returns a widget',
        if (!path.startsWith('lib/core/theme/') &&
            RegExp(r'\bColors\.(?!transparent)|\bColor(\.from\w+)?\(').hasMatch(source))
          '$path names a colour',
      ],
    ]);
  });
}
