import 'package:mobile/domain/entities/auth/farm_settings_entity.dart';
import 'package:mobile/domain/repositories/auth/auth_repository.dart';
import 'package:mobile/domain/result.dart';

class UpdateFarmSettingsUseCase {
  UpdateFarmSettingsUseCase({required this.repository});

  final AuthRepository repository;

  Future<Result<FarmSettingsEntity>> call(String currencyCode) =>
      repository.updateFarmSettings(currencyCode);
}
