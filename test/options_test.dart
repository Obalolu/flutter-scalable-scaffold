import 'dart:io';

import 'package:scalable_scaffold/src/options.dart';
import 'package:scalable_scaffold/src/problem.dart';
import 'package:test/test.dart';

void main() {
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('scaffold'));
  tearDown(() => folder.deleteSync(recursive: true));

  Options create(List<String> extra) => Options.parse([
    ...['create', '--name', 'my_app', '--org', 'com.me', '--dir', folder.path],
    ...extra,
  ]);
  void refuses(List<String> extra, String why) => expect(
    () => create(extra),
    throwsA(isA<Problem>().having((p) => p.message, 'message', contains(why))),
    reason: '$extra',
  );

  test('sign-in follows the backend unless told otherwise', () {
    expect(create([]).auth, 'none');
    expect(create(['--backend', 'firebase']).auth, 'firebase');
    expect(create(['--backend', 'custom+supabase']).auth, 'supabase');
    expect(create(['--backend', 'custom+firebase', '--auth', 'custom']).auth, 'custom');
    expect(create(['--backend', 'firebase']).services, {'firestore', 'auth'});
    expect(create(['--backend', 'custom+firebase', '--auth', 'none']).services, isEmpty);
  });

  test('refuses what would break later', () {
    refuses(['--feature', 'class'], 'already means something');
    refuses(['--feature', 'My Orders'], 'lowercase');
    refuses(['--title', 'Ada "the" App'], 'quotes');
    refuses(['--title', r'$HOME'], 'quotes');
    refuses(['--backend', 'firebase+supabase'], 'can’t be');
    refuses(['--backend', 'custom+none'], 'none');
    refuses(['--backend', 'none', '--auth', 'custom'], 'include custom');
    refuses(['--firebase', 'auth'], 'include firebase');
    refuses(['--flavors', 'dev'], 'at least two');
    refuses(['--flavors', 'prod,dev'], 'ending in prod');
    refuses(['--flavors', 'testing,prod'], 'testing');
    refuses(['--languages', 'english'], 'codes');
    refuses(['--dev-url', 'localhost:3000'], 'https');
    refuses(['--state', 'provider'], 'provider');
    refuses(['--what'], '--what');
    refuses(['--state'], 'needs a value');
  });

  test('never makes an app on top of something', () {
    File('${folder.path}/my_app').createSync();
    refuses([], 'already exists');
  });

  test('a new feature matches the app it goes into', () {
    void put(String path, String text) => File('${folder.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(text);
    put('pubspec.yaml', 'name: shop\ndependencies:\n  flutter_riverpod: ^3.0.0\n  dio: ^5.0.0\n');
    put('lib/core/error/result.dart', '');
    put('lib/core/network/api_client.dart', '');
    final options = Options.parse(['feature', '--feature', 'orders', '--dir', folder.path]);
    expect(options.name, 'shop');
    expect(options.state, 'riverpod');
    expect(options.flags, containsAll(['riverpod', 'custom', 'remote_items']));
    expect(options.flags, isNot(contains('auth')));
  });
}
