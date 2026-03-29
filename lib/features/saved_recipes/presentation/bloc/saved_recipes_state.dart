part of 'saved_recipes_bloc.dart';

abstract class SavedRecipesState extends Equatable {
  const SavedRecipesState();

  @override
  List<Object?> get props => [];
}

class SavedRecipesInitial extends SavedRecipesState {
  const SavedRecipesInitial();
}

class SavedRecipesLoading extends SavedRecipesState {
  const SavedRecipesLoading();
}

class SavedRecipesLoaded extends SavedRecipesState {
  const SavedRecipesLoaded({
    required this.receipts,
    required this.marts,
    required this.filterMartId,
  });

  final List<ScannedReceipt> receipts;
  final List<Mart> marts;
  final String? filterMartId;

  @override
  List<Object?> get props => [receipts, marts, filterMartId];
}

class SavedRecipesError extends SavedRecipesState {
  const SavedRecipesError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
