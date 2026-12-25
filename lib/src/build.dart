import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'native_flavors.dart';
import 'options.dart';
import 'problem.dart';
import 'templates.dart';
import 'words.dart';

Future<void> _run(String command, List<String> args, String dir) async {
  stdout.writeln('\n> $command ${args.length > 8 ? '${args.first} …' : args.join(' ')}');
  final process = await Process.start(
    command,
    args,
    workingDirectory: dir,
    mode: ProcessStartMode.inheritStdio,
    runInShell: Platform.isWindows,
  );
  final code = await process.exitCode;
  if (code != 0) throw Problem('"$command ${args.first}" stopped with code $code. See above.');
}

/// The Flutter in use, such as 3.50.1.
Future<String> _flutterVersion() async {
  final result = await Process.run('flutter', [
    '--version',
    '--machine',
  ], runInShell: Platform.isWindows);
  final text = result.stdout as String;
  try {
    final info = jsonDecode(text.substring(text.indexOf('{'))) as Map<String, Object?>;
    return info['frameworkVersion']! as String;
  } on Object {
    throw Problem('I couldn’t run flutter. Is it installed and on your PATH?');
  }
}

/// Files an app that already exists should decide for itself.
const _ownedByExistingApp = {
  ...{'README.md', 'AGENTS.md', 'analysis_options.yaml', '.fvmrc'},
  ...{'lib/main.dart', 'lib/bootstrap.dart', 'lib/app/app.dart'},
  ...{'test/app_test.dart', 'test/architecture_test.dart', '.github/workflows/check.yml'},
};

Future<void> build(Options o) async {
  try {
    await _build(o);
  } on Problem catch (e) {
    if (o.mode != Mode.create || !Directory(o.root).existsSync()) rethrow;
    throw Problem(
      '${e.message}\n\n${o.root} is only half made. If the lines above mention a socket or '
      'network error, delete that folder and run this again.',
    );
  }
}

Future<void> _build(Options o) async {
  final lib = await Isolate.resolvePackageUri(Uri.parse('package:scalable_scaffold/'));
  if (lib == null) throw Problem('I can’t find my own templates.');
  final templates = Directory.fromUri(lib.resolve('../templates/'));
  final flutter = await _flutterVersion();
  final creating = o.mode == Mode.create;

  if (creating && !o.dryRun) {
    final parent = Directory(o.root).parent..createSync(recursive: true);
    await _run('flutter', [
      ...['create', '--empty', '--org', o.org],
      ...['--platforms', o.platforms.join(','), o.name],
    ], parent.path);
    // Flutter's own starter files, made a moment ago. Ours replace them.
    for (final f in ['lib/main.dart', 'README.md', 'analysis_options.yaml', 'test']) {
      final type = FileSystemEntity.typeSync('${o.root}/$f');
      if (type == FileSystemEntityType.file) File('${o.root}/$f').deleteSync();
      if (type == FileSystemEntityType.directory) {
        Directory('${o.root}/$f').deleteSync(recursive: true);
      }
    }
  }

  final pubspecFile = File('${o.root}/pubspec.yaml');
  final pubspec = pubspecFile.existsSync() ? pubspecFile.readAsStringSync() : '';
  // Newer Flutter keeps Material in its own package.
  final material = usesPackage(pubspec, 'material_ui')
      ? 'package:material_ui/material_ui.dart'
      : 'package:flutter/material.dart';

  final files = <String, String>{};
  for (final file in templates.listSync(recursive: true).whereType<File>()) {
    var path = file.path.substring(templates.path.length).replaceAll(r'\', '/');
    // Names that would mean something to tools and agents working on this repo.
    path = path.replaceFirst(RegExp('^dot_'), '.').replaceFirst(RegExp('^new_'), '');
    if (path.endsWith('.DS_Store')) continue;
    if (o.mode == Mode.feature && !path.contains('features/sample/')) continue;
    if (o.mode == Mode.add && _ownedByExistingApp.contains(path)) continue;
    final text = fill(
      choose(file.readAsStringSync(), o.flags),
      o,
      material: material,
      flutter: flutter,
    );
    // A file whose every line was left out isn't needed at all.
    if (text.trim().isNotEmpty) {
      files[fill(path, o, material: material, flutter: flutter)] = text;
    }
  }
  if (o.mode != Mode.feature) files.addAll(_settings(o));
  if (creating) files['.vscode/launch.json'] = _launchFile(o);
  if (o.languages.isNotEmpty) files.addAll(_languages(o));

  final written = <String>[], kept = <String>[];
  for (final MapEntry(key: path, value: text)
      in files.entries.toList()..sort((a, b) => a.key.compareTo(b.key))) {
    final target = File('${o.root}/$path');
    if (target.existsSync()) {
      kept.add(path);
      continue;
    }
    written.add(path);
    if (o.dryRun) continue;
    target.createSync(recursive: true);
    target.writeAsStringSync(text);
  }

  final packages = [
    if (o.mode != Mode.feature) ..._packages(o).where((p) => !usesPackage(pubspec, p)),
  ];
  if (o.dryRun) {
    stdout.writeln('Would write to ${o.root}:\n  ${written.join('\n  ')}');
    if (kept.isNotEmpty) stdout.writeln('Would keep yours:\n  ${kept.join('\n  ')}');
    if (packages.isNotEmpty) stdout.writeln('Would add: ${packages.join(', ')}');
    return;
  }

  // No version numbers here on purpose: pub picks the newest that fit your SDK.
  if (packages.isNotEmpty) await _run('flutter', ['pub', 'add', ...packages], o.root);
  if (o.languages.isNotEmpty && o.mode != Mode.feature) await _addLanguages(o);
  final notes = creating ? addNativeFlavors(o.root, o.title, o.flavors) : <String>[];
  if (creating && o.languages.isNotEmpty) listIosLanguages(o.root, o.languages);

  final dart = [
    for (final f in written)
      if (f.endsWith('.dart')) f,
  ];
  // The right import order depends on the app's name. Only ever in our own files.
  final ours = creating
      ? ['.']
      : [
          if (o.mode == Mode.feature)
            for (final d in ['lib', 'test'])
              if (Directory('${o.root}/$d/features/${o.feature}').existsSync())
                '$d/features/${o.feature}',
        ];
  for (final d in ours) {
    await _run('dart', ['fix', '--apply', '--code=directives_ordering,unused_import', d], o.root);
  }
  await _run('dart', ['format', ...dart], o.root);
  if (o.check) {
    await _run('flutter', [
      'analyze',
      if (o.mode == Mode.add) '--no-fatal-infos',
      if (!creating) ...dart,
    ], o.root);
    final tests = [
      for (final f in dart)
        if (f.endsWith('_test.dart')) f,
    ];
    if (tests.isNotEmpty) await _run('flutter', ['test', ...tests], o.root);
  }

  stdout.writeln('\nWrote ${written.length} files to ${o.root}.');
  if (kept.isNotEmpty) stdout.writeln('Left yours alone:\n  ${kept.join('\n  ')}');
  stdout.writeln('\nNext:');
  for (final step in [...notes, ..._next(o)]) {
    stdout.writeln('- $step');
  }
}

List<String> _packages(Options o) => [
  ...['equatable', 'go_router'],
  if (o.state == 'bloc') ...['flutter_bloc', 'get_it'] else 'flutter_riverpod',
  if (o.backend.contains('custom')) 'dio',
  if (o.auth == 'custom') 'flutter_secure_storage',
  if (o.backend.contains('supabase')) 'supabase_flutter',
  if (o.backend.contains('firebase')) ...[
    'firebase_core',
    for (final s in o.services) firebasePackages[s]!,
  ],
];

Map<String, String> _settings(Options o) {
  const write = JsonEncoder.withIndent('  ');
  return {
    for (final flavor in o.flavors)
      'env/$flavor.json':
          '${write.convert({
            'APP_ENV': flavor,
            if (flavor != 'prod' && !o.backend.contains('none')) 'FAKE_DATA': 'true',
            if (o.backend.contains('custom')) 'API_URL': (flavor == 'prod' ? o.prodUrl : o.devUrl) ?? '',
            if (o.backend.contains('supabase')) ...{'SUPABASE_URL': '', 'SUPABASE_KEY': ''},
          })}\n',
  };
}

String _launchFile(Options o) {
  final mobile = o.platforms.any((p) => p == 'android' || p == 'ios');
  return '${const JsonEncoder.withIndent('  ').convert({
    'version': '0.2.0',
    'configurations': [
      for (final flavor in o.flavors) {
          'name': flavor,
          'type': 'dart',
          'request': 'launch',
          'program': 'lib/main.dart',
          'args': [
            if (mobile) ...['--flavor', flavor],
            '--dart-define-from-file=env/$flavor.json',
          ],
        },
    ],
  })}\n';
}

Map<String, String> _languages(Options o) => {
  'l10n.yaml':
      'arb-dir: lib/l10n\n'
      'template-arb-file: app_${o.languages.first}.arb\n'
      'output-dir: lib/l10n/gen\n'
      'output-localization-file: app_localizations.dart\n'
      'nullable-getter: false\n',
  for (final l in o.languages)
    'lib/l10n/app_$l.arb':
        '${const JsonEncoder.withIndent('  ').convert({'@@locale': l, 'appTitle': o.title})}\n',
};

Future<void> _addLanguages(Options o) async {
  await _run('flutter', [
    ...['pub', 'add', 'flutter_localizations', '--sdk=flutter'],
  ], o.root);
  await _run('flutter', ['pub', 'add', 'intl:any'], o.root);
  final file = File('${o.root}/pubspec.yaml');
  final text = file.readAsStringSync();
  if (!text.contains(RegExp(r'^  generate: true', multiLine: true))) {
    file.writeAsStringSync(
      text.replaceFirst(RegExp(r'^flutter:\n', multiLine: true), 'flutter:\n  generate: true\n'),
    );
  }
  await _run('flutter', ['gen-l10n'], o.root);
}

List<String> _next(Options o) {
  final fake = o.mode != Mode.feature && !o.backend.contains('none');
  final name = pascal(o.feature);
  return [
    if (o.mode == Mode.create)
      'Run it: cd ${o.name} && flutter run --flavor dev --dart-define-from-file=env/dev.json',
    if (o.mode == Mode.add) 'Your main.dart wasn’t touched. references/existing-app.md joins them.',
    if (o.mode == Mode.feature) ...[
      if (o.state == 'bloc')
        'Call register$name(get) in lib/app/dependencies.dart, next to the others.',
      'Add a route for ${name}Screen in lib/app/router.dart.',
    ],
    if (fake)
      'It runs on sample data. When the backend is ready, take FAKE_DATA out of env/dev.json.',
    if (fake && o.backend.contains('custom') && (o.devUrl == null || o.prodUrl == null))
      'Put your API addresses in env/.',
    if (fake && o.backend.contains('supabase'))
      'Put your Supabase address and publishable key in env/.',
    if (fake && o.backend.contains('firebase'))
      'Connect Firebase, once for each environment: references/backends.md.',
    if (o.languages.any((l) => {'yo', 'ig', 'ha', 'pcm'}.contains(l)))
      'Flutter has no Material texts for some of your languages: references/extras.md.',
  ];
}
