part of 'saved_recipes_bloc.dart';

abstract class SavedRecipesEvent extends Equatable {
  const SavedRecipesEvent();

  @override
  List<Object?> get props => [];
}

class SavedRecipesLoadEvent extends SavedRecipesEvent {
  const SavedRecipesLoadEvent({this.martId});

  /// `null` = all receipts; otherwise filter by mart (`mart_id`).
  final String? martId;

  @override
  List<Object?> get props => [martId];
}
