import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/ledger/ledger_repository.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_entity.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_write_params_entity.dart';
import 'package:mobile/domain/result.dart';

class UpdateLedgerEntryUseCase {
  UpdateLedgerEntryUseCase({required this.repository});

  final LedgerRepository repository;

  Future<Result<LedgerEntryEntity>> call(
    String entryId,
    LedgerEntryWriteParamsEntity params,
  ) async {
    try {
      return Success(await repository.updateEntry(entryId, params));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}
