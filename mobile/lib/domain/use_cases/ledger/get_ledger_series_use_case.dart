import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/ledger/ledger_repository.dart';
import 'package:mobile/domain/entities/ledger/ledger_series_entity.dart';
import 'package:mobile/domain/result.dart';

class GetLedgerSeriesUseCase {
  GetLedgerSeriesUseCase({required this.repository});

  final LedgerRepository repository;

  Future<Result<LedgerSeriesEntity>> call({
    required String from,
    required String to,
    required String grain,
  }) async {
    try {
      return Success(
        await repository.getSeries(from: from, to: to, grain: grain),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}
