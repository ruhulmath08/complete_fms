import 'package:mobile/domain/failures.dart';
import 'package:mobile/domain/repositories/ledger/ledger_repository.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_entity.dart';
import 'package:mobile/domain/entities/ledger/ledger_entry_write_params_entity.dart';
import 'package:mobile/domain/result.dart';

class CreateLedgerEntryUseCase {
  CreateLedgerEntryUseCase({required this.repository});

  final LedgerRepository repository;

  Future<Result<LedgerEntryEntity>> call(
    LedgerEntryWriteParamsEntity params,
  ) async {
    try {
      return Success(await repository.createEntry(params));
    } on Failure catch (failure) {
      return Err(failure);
    }
  }
}
