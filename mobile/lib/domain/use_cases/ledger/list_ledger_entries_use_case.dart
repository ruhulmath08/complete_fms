import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/ledger/ledger_repository.dart';
import 'package:mobile/domain/entities/common/paged_result_entity.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_entity.dart';
import 'package:mobile/domain/result.dart';

class ListLedgerEntriesUseCase {
  ListLedgerEntriesUseCase({required this.repository});

  final LedgerRepository repository;

  Future<Result<PagedResultEntity<LedgerEntryEntity>>> call({
    bool includeArchived = false,
    String? from,
    String? to,
  }) async {
    try {
      return Success(
        await repository.listEntries(
          includeArchived: includeArchived,
          from: from,
          to: to,
        ),
      );
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}
