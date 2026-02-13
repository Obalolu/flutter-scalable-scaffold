import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_state.freezed.dart';

@freezed
class HomeState with _$HomeState {
  const factory HomeState.initial() = _Initial;
  const factory HomeState.loading() = _Loading;
  const factory HomeState.loaded(List<HomeEntity> items) = _Loaded;
  const factory HomeState.error(String message) = _Error;
  const factory HomeState.creating() = _Creating;
  const factory HomeState.created() = _Created;
  const factory HomeState.deleting() = _Deleting;
  const factory HomeState.deleted() = _Deleted;
}
