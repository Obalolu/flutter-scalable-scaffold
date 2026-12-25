// #if bloc
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../domain/sample_item.dart';
import '../domain/sample_repository.dart';

sealed class SampleState extends Equatable {
  const SampleState();

  @override
  List<Object?> get props => [];
}

final class SampleLoading extends SampleState {
  const SampleLoading();
}

final class SampleFailed extends SampleState {
  const SampleFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class SampleReady extends SampleState {
  const SampleReady(this.items, {this.problem});

  final List<SampleItem> items;

  /// An add or remove that failed. The list stays on screen.
  final SampleProblem? problem;

  @override
  List<Object?> get props => [items, problem];
}

/// Compared by identity, so the same message twice is shown twice.
class SampleProblem {
  SampleProblem(this.message);

  final String message;
}

class SampleCubit extends Cubit<SampleState> {
  SampleCubit(this._repository) : super(const SampleLoading());

  final SampleRepository _repository;

  Future<void> load() async {
    emit(const SampleLoading());
    final result = await _repository.all();
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => SampleReady(value),
      Err(:final failure) => SampleFailed(failure.message),
    });
  }

  Future<void> add(String title) async =>
      _apply(await _repository.add(title), (items, item) => [...items, item]);

  Future<void> remove(String id) async => _apply(
    await _repository.remove(id),
    (items, _) => [
      for (final item in items)
        if (item.id != id) item,
    ],
  );

  /// Changes the list as it is now, not as it was when the request left, so two
  /// changes at once don't undo each other.
  void _apply<T>(Result<T> result, List<SampleItem> Function(List<SampleItem>, T) change) {
    if (isClosed) return;
    if (state case SampleReady(:final items)) {
      emit(switch (result) {
        Ok(:final value) => SampleReady(change(items, value)),
        Err(:final failure) => SampleReady(items, problem: SampleProblem(failure.message)),
      });
    }
  }
}
// #endif
