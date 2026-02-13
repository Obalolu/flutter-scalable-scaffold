sealed class HomeEvent {
  const HomeEvent();
}

class LoadData extends HomeEvent {}

class RefreshData extends HomeEvent {}

class CreateItem extends HomeEvent {
  final String title;
  final String description;

  const CreateItem({required this.title, required this.description});
}

class UpdateItem extends HomeEvent {
  final String id;
  final String title;
  final String description;

  const UpdateItem({
    required this.id,
    required this.title,
    required this.description,
  });
}

class DeleteItem extends HomeEvent {
  final String id;

  const DeleteItem({required this.id});
}
