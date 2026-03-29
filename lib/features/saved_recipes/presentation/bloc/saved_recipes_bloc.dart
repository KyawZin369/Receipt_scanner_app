import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/mart.dart';
import '../../../../domain/entities/scanned_receipt.dart';
import '../../../../domain/usecases/get_marts_usecase.dart';
import '../../../../domain/usecases/get_receipts_usecase.dart';

part 'saved_recipes_event.dart';
part 'saved_recipes_state.dart';

class SavedRecipesBloc extends Bloc<SavedRecipesEvent, SavedRecipesState> {
  SavedRecipesBloc({
    required this.getReceipts,
    required this.getMarts,
  }) : super(const SavedRecipesInitial()) {
    on<SavedRecipesLoadEvent>(_onLoad);
  }

  final GetReceiptsUseCase getReceipts;
  final GetMartsUseCase getMarts;

  Future<void> _onLoad(
    SavedRecipesLoadEvent event,
    Emitter<SavedRecipesState> emit,
  ) async {
    emit(const SavedRecipesLoading());
    final martsResult = await getMarts();
    final marts = martsResult.fold((_) => <Mart>[], (list) => list);
    final receiptsResult =
        await getReceipts(GetReceiptsParams(martId: event.martId));
    receiptsResult.fold(
      (failure) => emit(SavedRecipesError(failure.message)),
      (receipts) => emit(
        SavedRecipesLoaded(
          receipts: receipts,
          marts: marts,
          filterMartId: event.martId,
        ),
      ),
    );
  }
}
