import 'dart:io';

import 'options.dart';
import 'words.dart';

/// Asks only what changes the result, and turns the answers into arguments.
/// Pressing Enter takes the answer in brackets.
List<String> ask() {
  stdout.writeln('A few questions, then a working app. Enter takes the answer in [brackets].\n');
  final name = _text('Package name, like my_app', check: Options.nameProblem);
  final title = _text('Name people will see', fallback: spaced(name));
  final org = _text('Your domain backwards, like com.mycompany', check: Options.orgProblem);
  final feature = _text(
    'First thing people do in it, in a word',
    fallback: 'home',
    check: Options.nameProblem,
  );
  final backend = _pick('Where does its data live?', {
    'custom': 'My own API',
    'firebase': 'Firebase',
    'supabase': 'Supabase',
    'custom+firebase': 'My own API, with Firebase for sign-in, push or crash reports',
    'custom+supabase': 'My own API, with Supabase for sign-in',
    'none': 'Nowhere yet',
  });
  final parts = backend.split('+');
  final other = parts.where((p) => p != 'custom' && p != 'none').firstOrNull;
  final auth = backend == 'none'
      ? 'none'
      : _pick('Who handles sign-in?', {
          ?other: spaced(other),
          if (parts.contains('custom')) 'custom': 'My own API, with email and password',
          'none': 'Nobody. It has no accounts',
        });
  final url = parts.contains('custom')
      ? _text(
          'API address while developing, or Enter to add it later',
          fallback: '',
          check: Options.urlProblem,
        )
      : '';
  final state = _pick('How should screens hold their state?', {
    'bloc': 'Bloc. More structure, good for teams',
    'riverpod': 'Riverpod. Less to write, good on your own',
  });
  final flavors = _pick('Which environments?', {
    'dev,prod': 'Dev and prod',
    'dev,staging,prod': 'Dev, staging and prod',
  });
  final languages = _text(
    'Languages, like en,fr, or Enter for English only',
    fallback: '',
  ).replaceAll(' ', '');
  return [
    'create',
    ...['--name', name, '--title', title, '--org', org, '--feature', feature],
    ...['--backend', backend, '--auth', auth, '--state', state, '--flavors', flavors],
    if (url.isNotEmpty) ...['--dev-url', url],
    if (languages.isNotEmpty) ...['--languages', languages],
  ];
}

String _text(String question, {String? fallback, String? Function(String)? check}) {
  while (true) {
    stdout.write('$question${fallback == null || fallback.isEmpty ? '' : ' [$fallback]'}: ');
    final line = stdin.readLineSync();
    if (line == null) exit(1);
    final answer = line.trim();
    if (answer.isEmpty) {
      if (fallback != null) return fallback;
      continue;
    }
    final problem = check?.call(answer);
    if (problem == null) return answer;
    stdout.writeln('  $problem');
  }
}

String _pick(String question, Map<String, String> choices) {
  final keys = choices.keys.toList();
  stdout.writeln('\n$question');
  for (final (i, key) in keys.indexed) {
    stdout.writeln('  ${i + 1}. ${choices[key]}');
  }
  while (true) {
    stdout.write('1 to ${keys.length} [1]: ');
    final line = stdin.readLineSync();
    if (line == null) exit(1);
    final n = line.trim().isEmpty ? 1 : int.tryParse(line.trim());
    if (n != null && n > 0 && n <= keys.length) {
      stdout.writeln();
      return keys[n - 1];
    }
  }
}
