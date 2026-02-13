import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../core/utils/app_logger.dart';
import '../../domain/repositories/home_repository.dart';
import '../../domain/entities/home_entity.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository _repository;

  HomeBloc({required HomeRepository repository})
    : _repository = repository,
      super(const HomeState.initial()) {
    on<LoadData>(_onLoadData);
    on<RefreshData>(_onRefreshData);
    on<CreateItem>(_onCreateItem);
    on<UpdateItem>(_onUpdateItem);
    on<DeleteItem>(_onDeleteItem);
  }

  Future<void> _onLoadData(LoadData event, Emitter<HomeState> emit) async {
    emit(const HomeState.loading());

    final result = await _repository.getItems();

    result.fold(
      (failure) => emit(HomeState.error(failure.message)),
      (items) => emit(HomeState.loaded(items)),
    );
  }

  Future<void> _onRefreshData(
    RefreshData event,
    Emitter<HomeState> emit,
  ) async {
    await _onLoadData(LoadData(), emit);
  }

  Future<void> _onCreateItem(CreateItem event, Emitter<HomeState> emit) async {
    emit(const HomeState.creating());

    final item = HomeEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: event.title,
      description: event.description,
      createdAt: DateTime.now(),
    );

    final result = await _repository.createItem(item);

    result.fold((failure) => emit(HomeState.error(failure.message)), (_) {
      emit(const HomeState.created());
      add(LoadData());
    });
  }

  Future<void> _onUpdateItem(UpdateItem event, Emitter<HomeState> emit) async {
    final currentState = state;
    if (currentState is HomeState_Loaded) {
      final item = HomeEntity(
        id: event.id,
        title: event.title,
        description: event.description,
        createdAt: DateTime.now(),
      );

      final result = await _repository.updateItem(item);

      result.fold(
        (failure) => emit(HomeState.error(failure.message)),
        (_) => add(LoadData()),
      );
    }
  }

  Future<void> _onDeleteItem(DeleteItem event, Emitter<HomeState> emit) async {
    emit(const HomeState.deleting());

    final result = await _repository.deleteItem(event.id);

    result.fold((failure) => emit(HomeState.error(failure.message)), (_) {
      emit(const HomeState.deleted());
      add(LoadData());
    });
  }
}
