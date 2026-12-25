// #if firestore
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../domain/sample_item.dart';
import '../domain/sample_repository.dart';

/// Reads the `sample` collection. Who may see what is decided by your
/// Firestore rules, not here.
class FirestoreSampleRepository implements SampleRepository {
  FirestoreSampleRepository([FirebaseFirestore? store])
    : _items = (store ?? FirebaseFirestore.instance).collection('sample');

  final CollectionReference<Map<String, dynamic>> _items;

  @override
  Future<Result<List<SampleItem>>> all() => _try(() async {
    final found = await _items.orderBy('createdAt').limit(100).get();
    return [
      for (final doc in found.docs) SampleItem(id: doc.id, title: doc.data()['title'] as String),
    ];
  });

  @override
  Future<Result<SampleItem>> add(String title) => _try(() async {
    final doc = await _items.add({'title': title, 'createdAt': FieldValue.serverTimestamp()});
    return SampleItem(id: doc.id, title: title);
  });

  @override
  Future<Result<void>> remove(String id) => _try(() => _items.doc(id).delete());

  static Future<Result<T>> _try<T>(Future<T> Function() work) async {
    try {
      return Ok(await work());
    } on FirebaseException catch (e) {
      return Err(switch (e.code) {
        'unavailable' => const Offline(),
        'deadline-exceeded' => const TimedOut(),
        'unauthenticated' => const SignedOut(),
        'permission-denied' => const Rejected('You don’t have access to this.'),
        _ => Unexpected(e),
      });
    } catch (e) {
      return Err(Unexpected(e));
    }
  }
}
// #endif
