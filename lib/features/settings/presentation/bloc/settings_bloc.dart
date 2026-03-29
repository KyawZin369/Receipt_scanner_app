import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/mart.dart';
import '../../../../domain/usecases/get_marts_usecase.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc({required this.getMarts}) : super(const SettingsInitial()) {
    on<SettingsLoadEvent>(_onLoad);
  }

  final GetMartsUseCase getMarts;

  Future<void> _onLoad(
    SettingsLoadEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(const SettingsLoading());
    final result = await getMarts();
    result.fold(
      (failure) => emit(SettingsError(failure.message)),
      (marts) => emit(SettingsLoaded(marts)),
    );
  }
}
