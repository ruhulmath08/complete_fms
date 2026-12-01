part of 'farm_settings_bloc.dart';

sealed class FarmSettingsEvent {
  const FarmSettingsEvent();
}

final class FarmSettingsRequested extends FarmSettingsEvent {
  const FarmSettingsRequested();
}

final class FarmSettingsSubmitted extends FarmSettingsEvent {
  const FarmSettingsSubmitted(this.currencyCode);

  final String currencyCode;
}
