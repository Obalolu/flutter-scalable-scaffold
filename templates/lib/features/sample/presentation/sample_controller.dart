// #if riverpod
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../domain/sample_item.dart';
import '../sample_providers.dart';

final sampleProvider = AsyncNotifierProvider<SampleController, List<SampleItem>>(
  SampleController.new,
  // The screen has a retry button, so don't also retry behind its back.
  retry: (_, _) => null,
);

class SampleController extends AsyncNotifier<List<SampleItem>> {
  @override
  Future<List<SampleItem>> build() async =>
      switch (await ref.watch(sampleRepositoryProvider).all()) {
        Ok(:final value) => value,
        Err(:final failure) => throw failure,
      };

  /// Returns what went wrong, or null. The list stays on screen either way.
  Future<Failure?> add(String title) async {
    final result = await ref.read(sampleRepositoryProvider).add(title);
    if (!ref.mounted) return null;
    switch (result) {
      case Ok(:final value):
        state = AsyncData([...?state.value, value]);
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  Future<Failure?> remove(String id) async {
    final result = await ref.read(sampleRepositoryProvider).remove(id);
    if (!ref.mounted) return null;
    switch (result) {
      case Ok():
        state = AsyncData([
          for (final item in state.value ?? const <SampleItem>[])
            if (item.id != id) item,
        ]);
        return null;
      case Err(:final failure):
        return failure;
    }
  }
}
// #endif
