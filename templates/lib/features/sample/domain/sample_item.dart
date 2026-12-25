import 'package:equatable/equatable.dart';

class SampleItem extends Equatable {
  const SampleItem({required this.id, required this.title});

  final String id;
  final String title;

  @override
  List<Object?> get props => [id, title];
}
