part of 'dashboard_bloc.dart';

sealed class DashboardEvent {
  const DashboardEvent();
}

final class DashboardRequested extends DashboardEvent {
  const DashboardRequested({
    required this.from,
    required this.to,
    required this.grain,
    required this.requestId,
  });

  final String from;
  final String to;
  final String grain;
  final int requestId;
}
