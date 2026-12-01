import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/dashboard/dashboard_repository.dart';
import 'package:mobile/domain/entities/dashboard/dashboard_aggregates_entity.dart';
import 'package:mobile/domain/result.dart';

class GetDashboardAggregatesUseCase {
  GetDashboardAggregatesUseCase({required this.repository});

  final DashboardRepository repository;

  Future<Result<DashboardAggregatesEntity>> call({
    required String from,
    required String to,
    required String grain,
  }) async {
    try {
      return Success(
        await repository.getAggregates(from: from, to: to, grain: grain),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}
