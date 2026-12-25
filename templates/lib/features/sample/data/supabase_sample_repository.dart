// #if supabase_items
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../domain/sample_item.dart';
import '../domain/sample_repository.dart';

/// Reads the `sample` table. Turn on row level security for it: the key in the
/// app is public, so those rules are all that protects the data.
class SupabaseSampleRepository implements SampleRepository {
  SupabaseSampleRepository([SupabaseClient? client]) : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<Result<List<SampleItem>>> all() => _try(() async {
    final rows = await _client.from('sample').select('id, title').order('created_at').limit(100);
    return [for (final row in rows) _item(row)];
  });

  @override
  Future<Result<SampleItem>> add(String title) => _try(
    () async =>
        _item(await _client.from('sample').insert({'title': title}).select('id, title').single()),
  );

  @override
  Future<Result<void>> remove(String id) =>
      _try<void>(() async => _client.from('sample').delete().eq('id', id));

  static SampleItem _item(Map<String, dynamic> row) =>
      SampleItem(id: '${row['id'] as Object}', title: row['title'] as String);

  static Future<Result<T>> _try<T>(Future<T> Function() work) async {
    try {
      return Ok(await work());
    } on SocketException {
      return const Err(Offline());
    } on PostgrestException catch (e) {
      return Err(switch (e.code) {
        '42501' => const Rejected('You don’t have access to this.'),
        'PGRST301' || 'PGRST303' => const SignedOut(),
        _ => Unexpected(e),
      });
    } catch (e) {
      return Err(Unexpected(e));
    }
  }
}
// #endif
