import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/ledger/ledger_repository.dart';
import 'package:mobile/domain/entities/ledger/period_totals_entity.dart';
import 'package:mobile/domain/result.dart';

class GetPeriodTotalsUseCase {
  GetPeriodTotalsUseCase({required this.repository});

  final LedgerRepository repository;

  Future<Result<PeriodTotalsEntity>> call({
    required String from,
    required String to,
  }) async {
    try {
      return Success(await repository.getPeriodTotals(from: from, to: to));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}
