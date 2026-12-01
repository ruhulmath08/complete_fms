import 'package:mobile/domain/entities/auth/owner_profile_entity.dart';
import 'package:mobile/domain/repositories/auth/auth_repository.dart';
import 'package:mobile/domain/result.dart';

class GetProfileUseCase {
  GetProfileUseCase({required this.repository});

  final AuthRepository repository;

  Future<Result<OwnerProfileEntity>> call() => repository.getProfile();
}
