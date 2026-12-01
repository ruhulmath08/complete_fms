part of 'dashboard_bloc.dart';

class DashboardState extends Equatable {
  const DashboardState({
    this.loading = true,
    this.errorMessage = '',
    this.data,
    this.requestId = 0,
  });

  final bool loading;
  final String errorMessage;
  final DashboardAggregatesEntity? data;
  final int requestId;

  @override
  List<Object?> get props => [loading, errorMessage, data, requestId];

  DashboardState copyWith({
    bool? loading,
    String? errorMessage,
    bool clearError = false,
    DashboardAggregatesEntity? data,
    int? requestId,
  }) {
    return DashboardState(
      loading: loading ?? this.loading,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      data: data ?? this.data,
      requestId: requestId ?? this.requestId,
    );
  }
}
