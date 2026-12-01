part of 'farm_settings_bloc.dart';

class FarmSettingsState extends Equatable {
  const FarmSettingsState({
    this.loading = true,
    this.saving = false,
    this.saved = false,
    this.errorMessage = '',
    this.currencyCode = '',
    this.applyCurrency = false,
    this.revision = 0,
  });

  final bool loading;
  final bool saving;
  final bool saved;
  final String errorMessage;
  final String currencyCode;
  final bool applyCurrency;
  final int revision;

  @override
  List<Object?> get props => [
    loading,
    saving,
    saved,
    errorMessage,
    currencyCode,
    applyCurrency,
    revision,
  ];

  FarmSettingsState copyWith({
    bool? loading,
    bool? saving,
    bool? saved,
    String? errorMessage,
    bool clearError = false,
    String? currencyCode,
    bool? applyCurrency,
  }) {
    return FarmSettingsState(
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      saved: saved ?? this.saved,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      currencyCode: currencyCode ?? this.currencyCode,
      applyCurrency: applyCurrency ?? false,
      revision: revision + 1,
    );
  }
}
