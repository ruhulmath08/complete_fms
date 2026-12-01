import 'package:mobile/domain/entities/auth/owner_profile_entity.dart';
import 'package:mobile/domain/entities/auth/sign_up_params_entity.dart';
import 'package:mobile/domain/repositories/auth/auth_repository.dart';
import 'package:mobile/domain/result.dart';

class SignUpUseCase {
  SignUpUseCase({required this.repository});

  final AuthRepository repository;

  Future<Result<OwnerProfileEntity>> call(SignUpParamsEntity params) =>
      repository.signUp(params);
}
