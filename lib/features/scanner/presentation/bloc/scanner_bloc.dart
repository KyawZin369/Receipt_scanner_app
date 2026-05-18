import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/scan_image_input.dart';
import '../../../../domain/entities/scanned_receipt.dart';
import '../../../../domain/usecases/scan_receipt_image_usecase.dart';
import '../../../../domain/usecases/submit_expense_usecase.dart';

part 'scanner_event.dart';
part 'scanner_state.dart';

class ScannerBloc extends Bloc<ScannerEvent, ScannerState> {
  ScannerBloc({
    required this.scanReceiptImage,
    required this.submitExpense,
  }) : super(const ScannerIdle()) {
    on<ScannerImagePickedEvent>(_onImagePicked);
    on<ScannerSaveExpenseEvent>(_onSaveExpense);
    on<ScannerResetEvent>(_onReset);
  }

  final ScanReceiptImageUseCase scanReceiptImage;
  final SubmitExpenseUseCase submitExpense;

  Future<void> _onImagePicked(
    ScannerImagePickedEvent event,
    Emitter<ScannerState> emit,
  ) async {
    if (state is ScannerScanning) return;
    emit(const ScannerScanning());
    final result = await scanReceiptImage(event.image);
    result.fold(
      (failure) => emit(ScannerError(failure.message)),
      (receipt) => emit(ScannerSuccess(receipt)),
    );
  }

  Future<void> _onSaveExpense(
    ScannerSaveExpenseEvent event,
    Emitter<ScannerState> emit,
  ) async {
    final result = await submitExpense(event.receipt);
    result.fold(
      (failure) => emit(ScannerError(failure.message)),
      (_) => emit(ScannerSaved(event.receipt)),
    );
  }

  void _onReset(ScannerResetEvent _, Emitter<ScannerState> emit) =>
      emit(const ScannerIdle());
}
