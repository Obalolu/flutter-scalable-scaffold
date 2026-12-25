import 'dart:io';

import 'problem.dart';
import 'words.dart';

const help = '''
Sets up a Flutter app you can build on.

  scalable_scaffold                 asks a few questions, then makes an app
  scalable_scaffold create ...      the same, with the answers given
  scalable_scaffold add ...         the core and one feature, into an app you have
  scalable_scaffold feature ...     one more feature, in an app made with this

  --name       create: package name, like my_app
  --org        create: your domain backwards, like com.mycompany
  --dir        create: folder to make the app in; otherwise the app's folder.
               Default: here
  --title      the name people see. Default: from --name
  --platforms  create: default android,ios
  --state      bloc (default) or riverpod
  --backend    custom (default), firebase, supabase, custom+firebase,
               custom+supabase or none
  --auth       who handles sign-in: custom, firebase, supabase or none.
               Default: firebase or supabase if you use one, else none
  --firebase   auth,firestore,storage,messaging,analytics,crashlytics.
               Default: firestore, plus auth when Firebase handles sign-in
  --feature    the first feature. Default: home
  --flavors    environments, ending in prod. Default: dev,prod
  --languages  like en,fr. Default: English, without translation files
  --dev-url    API address outside prod
  --prod-url   API address in prod
  --no-check   skip the analyzer and tests at the end
  --dry-run    say what would happen, and stop
''';

const firebasePackages = {
  'auth': 'firebase_auth',
  'firestore': 'cloud_firestore',
  'storage': 'firebase_storage',
  'messaging': 'firebase_messaging',
  'analytics': 'firebase_analytics',
  'crashlytics': 'firebase_crashlytics',
};

enum Mode { create, add, feature }

/// Every answer, checked before anything is written.
class Options {
  Options._({
    required this.mode,
    required this.root,
    required this.name,
    required this.org,
    required this.title,
    required this.platforms,
    required this.state,
    required this.backend,
    required this.auth,
    required this.services,
    required this.feature,
    required this.flavors,
    required this.languages,
    required this.devUrl,
    required this.prodUrl,
    required this.check,
    required this.dryRun,
  });

  final Mode mode;
  final String root, name, org, title, state, auth, feature;
  final List<String> platforms, flavors, languages;
  final Set<String> backend, services;
  final String? devUrl, prodUrl;
  final bool check, dryRun;

  /// What the templates' `#if` lines can ask about.
  Set<String> get flags {
    final custom = backend.contains('custom');
    final firestore = !custom && backend.contains('firebase') && services.contains('firestore');
    final supabase = !custom && backend.contains('supabase');
    return {
      state,
      ...backend,
      if (!backend.contains('none')) 'remote',
      if (custom || firestore || supabase) 'remote_items',
      if (firestore) 'firestore',
      if (supabase) 'supabase_items',
      if (auth != 'none') ...['auth', 'auth_$auth'],
      if (services.contains('crashlytics')) 'crashlytics',
      if (languages.isNotEmpty) 'l10n',
    };
  }

  static final _word = RegExp(r'^[a-z][a-z0-9]*(_[a-z0-9]+)*$');

  // Words Dart or the templates already use.
  static const _taken = {
    ...{'app', 'auth', 'core', 'shared', 'data', 'domain', 'presentation', 'test', 'flutter'},
    ...{'assert', 'break', 'case', 'catch', 'class', 'const', 'continue', 'default', 'do', 'else'},
    ...{'enum', 'extends', 'false', 'final', 'finally', 'for', 'if', 'in', 'is', 'new', 'null'},
    ...{'rethrow', 'return', 'super', 'switch', 'this', 'throw', 'true', 'try', 'var', 'void'},
    ...{'while', 'with', 'dart', 'result', 'failure', 'list'},
  };

  static String? nameProblem(String value) => !_word.hasMatch(value)
      ? 'Use lowercase words joined by _, like user_profile.'
      : _taken.contains(value)
      ? '"$value" already means something. Pick another.'
      : null;

  static String? orgProblem(String value) =>
      RegExp(r'^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$').hasMatch(value)
      ? null
      : 'It should look like com.mycompany.';

  static String? urlProblem(String value) {
    final url = Uri.tryParse(value);
    return url != null && {'http', 'https'}.contains(url.scheme) && url.host.isNotEmpty
        ? null
        : 'It should look like https://api.mycompany.com.';
  }

  factory Options.parse(List<String> args) {
    final mode = Mode.values.where((m) => m.name == args.firstOrNull).firstOrNull;
    if (mode == null) throw Problem('Start with create, add or feature. Try --help.');

    final known = {
      for (final m in RegExp(r'^  --([a-z-]+)', multiLine: true).allMatches(help)) m[1]!,
    };
    final given = <String, String>{};
    for (var i = 1; i < args.length; i++) {
      final key = args[i].startsWith('--') ? args[i].substring(2) : '';
      if (!known.contains(key)) throw Problem('I don’t know "${args[i]}". Try --help.');
      if (key == 'no-check' || key == 'dry-run') {
        given[key] = '';
      } else if (i + 1 < args.length && !args[i + 1].startsWith('--')) {
        given[key] = args[++i];
      } else {
        throw Problem('--$key needs a value.');
      }
    }

    void refuse(String key, String? problem) {
      if (problem != null) throw Problem('--$key: $problem');
    }

    Set<String> list(String key, String fallback, Set<String>? allowed, [String between = ',']) {
      final values = (given[key] ?? fallback).split(between).where((v) => v.isNotEmpty).toSet();
      final odd = allowed == null ? <String>{} : values.difference(allowed);
      if (odd.isNotEmpty) throw Problem('--$key doesn’t know "${odd.first}". Try --help.');
      return values;
    }

    final feature = given['feature'] ?? (mode == Mode.feature ? '' : 'home');
    if (feature.isEmpty) throw Problem('Which feature? Add --feature orders.');
    refuse('feature', nameProblem(feature));

    var dir = Directory(given['dir'] ?? '.').absolute.path;
    if (dir.endsWith('/.')) dir = dir.substring(0, dir.length - 2);
    final String name, root;
    var pubspec = '';
    if (mode == Mode.create) {
      name = given['name'] ?? (throw Problem('--name is needed.'));
      refuse('name', nameProblem(name));
      refuse('org', given['org'] == null ? 'is needed.' : orgProblem(given['org']!));
      root = '$dir/$name';
      if (FileSystemEntity.typeSync(root) != FileSystemEntityType.notFound) {
        throw Problem('$root already exists. Pick another name.');
      }
    } else {
      root = dir;
      final file = File('$root/pubspec.yaml');
      if (!file.existsSync()) throw Problem('There’s no pubspec.yaml in $root.');
      pubspec = file.readAsStringSync();
      name =
          RegExp(r'^name:\s*([a-z0-9_]+)', multiLine: true).firstMatch(pubspec)?[1] ??
          (throw Problem('$root/pubspec.yaml has no name.'));
    }
    final title = given['title'] ?? spaced(name);
    // It lands in Dart, JSON, Gradle, XML and an Xcode project.
    if (title.trim().isEmpty || RegExp(r'''['"\\$<>&\n;]''').hasMatch(title)) {
      throw Problem('--title can’t have quotes or any of \\ \$ < > & ;');
    }

    bool uses(String package) => usesPackage(pubspec, package);
    final has = File('$root/lib/core/network/api_client.dart').existsSync();
    final detected = mode != Mode.feature
        ? null
        : has
        ? 'custom'
        : uses('cloud_firestore')
        ? 'firebase'
        : uses('supabase_flutter')
        ? 'supabase'
        : 'none';
    final backend = list('backend', detected ?? 'custom', {
      'custom',
      'firebase',
      'supabase',
      'none',
    }, '+');
    if (backend.isEmpty ||
        backend.length > 2 ||
        backend.length == 2 && !backend.contains('custom')) {
      throw Problem('--backend can’t be "${given['backend']}". Try --help.');
    }
    if (backend.contains('none') && backend.length > 1) {
      throw Problem('--backend can’t be none and something else.');
    }

    final auth =
        given['auth'] ??
        (mode == Mode.feature
            ? 'none'
            : backend.where((b) => b == 'firebase' || b == 'supabase').firstOrNull ?? 'none');
    if (auth != 'none' && !backend.contains(auth)) {
      throw Problem('--auth $auth needs --backend to include $auth.');
    }

    if (given['firebase'] != null && !backend.contains('firebase')) {
      throw Problem('--firebase needs --backend to include firebase.');
    }
    final services = !backend.contains('firebase')
        ? <String>{}
        : {
            ...list(
              'firebase',
              backend.contains('custom') ? '' : 'firestore',
              firebasePackages.keys.toSet(),
            ),
            if (auth == 'firebase') 'auth',
          };

    final flavors = list('flavors', 'dev,prod', null).toList();
    if (flavors.length < 2 || flavors.last != 'prod') {
      throw Problem('--flavors needs at least two, ending in prod, like dev,staging,prod.');
    }
    for (final f in flavors) {
      // Gradle and Xcode refuse or misread the others.
      if (!RegExp(r'^[a-z][a-z0-9]*$').hasMatch(f) ||
          RegExp('^(test|androidtest|main|debug|profile|release|runner)').hasMatch(f)) {
        throw Problem('--flavors can’t have "$f". Use a short word, like staging.');
      }
    }

    final languages = list('languages', '', null).toList();
    for (final l in languages) {
      if (!RegExp(r'^[a-z]{2,3}$').hasMatch(l)) {
        throw Problem('--languages takes codes like en or fr, not "$l".');
      }
    }
    for (final key in ['dev-url', 'prod-url']) {
      if (given[key] case final url?) refuse(key, urlProblem(url));
    }

    if (mode == Mode.feature) {
      if (!File('$root/lib/core/error/result.dart').existsSync()) {
        throw Problem('This app has no lib/core/error/result.dart. Run add first.');
      }
      if (Directory('$root/lib/features/$feature').existsSync()) {
        throw Problem('lib/features/$feature already exists.');
      }
    }

    return Options._(
      mode: mode,
      root: root,
      name: name,
      org: given['org'] ?? '',
      title: title,
      platforms: list('platforms', 'android,ios', {
        ...{'android', 'ios', 'web', 'macos', 'windows', 'linux'},
      }).toList(),
      state: list(
        'state',
        uses('flutter_riverpod') && !uses('flutter_bloc') ? 'riverpod' : 'bloc',
        {'bloc', 'riverpod'},
      ).single,
      backend: backend,
      auth: auth,
      services: services,
      feature: feature,
      flavors: flavors,
      languages: languages,
      devUrl: given['dev-url'],
      prodUrl: given['prod-url'],
      check: !given.containsKey('no-check'),
      dryRun: given.containsKey('dry-run'),
    );
  }
}

bool usesPackage(String pubspec, String package) =>
    RegExp('^  $package:', multiLine: true).hasMatch(pubspec);
