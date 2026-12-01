import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/ledger/ledger_repository.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_entity.dart';
import 'package:mobile/domain/result.dart';

class ArchiveLedgerEntryUseCase {
  ArchiveLedgerEntryUseCase({required this.repository});

  final LedgerRepository repository;

  Future<Result<LedgerEntryEntity>> call(String entryId) async {
    try {
      return Success(await repository.archiveEntry(entryId));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}
