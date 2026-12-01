import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/use_cases/auth/get_farm_settings_use_case.dart';
import 'package:mobile/domain/use_cases/auth/update_farm_settings_use_case.dart';

part 'farm_settings_event.dart';

part 'farm_settings_state.dart';

class FarmSettingsBloc extends Bloc<FarmSettingsEvent, FarmSettingsState> {
  FarmSettingsBloc({
    required this.getFarmSettingsUseCase,
    required this.updateFarmSettingsUseCase,
  }) : super(const FarmSettingsState()) {
    on<FarmSettingsRequested>(_onRequested);
    on<FarmSettingsSubmitted>(_onSubmitted);
  }

  final GetFarmSettingsUseCase getFarmSettingsUseCase;
  final UpdateFarmSettingsUseCase updateFarmSettingsUseCase;

  Future<void> _onRequested(
    FarmSettingsRequested event,
    Emitter<FarmSettingsState> emit,
  ) async {
    emit(state.copyWith(loading: true, clearError: true, saved: false));
    final result = await getFarmSettingsUseCase();
    result.when(
      success: (settings) => emit(
        state.copyWith(
          loading: false,
          clearError: true,
          currencyCode: settings.currencyCode,
          applyCurrency: true,
          saved: false,
        ),
      ),
      failure: (failure) =>
          emit(state.copyWith(loading: false, errorMessage: failure.message)),
    );
  }

  Future<void> _onSubmitted(
    FarmSettingsSubmitted event,
    Emitter<FarmSettingsState> emit,
  ) async {
    emit(state.copyWith(saving: true, clearError: true, saved: false));
    final result = await updateFarmSettingsUseCase(event.currencyCode);
    result.when(
      success: (updated) => emit(
        state.copyWith(
          saving: false,
          clearError: true,
          currencyCode: updated.currencyCode,
          applyCurrency: true,
          saved: true,
        ),
      ),
      failure: (failure) =>
          emit(state.copyWith(saving: false, errorMessage: failure.message)),
    );
  }
}
