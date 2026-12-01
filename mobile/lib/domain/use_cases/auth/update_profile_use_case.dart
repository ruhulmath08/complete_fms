import 'package:mobile/domain/entities/auth/owner_profile_entity.dart';
import 'package:mobile/domain/repositories/auth/auth_repository.dart';
import 'package:mobile/domain/result.dart';

class UpdateProfileUseCase {
  UpdateProfileUseCase({required this.repository});

  final AuthRepository repository;

  Future<Result<OwnerProfileEntity>> call({
    String? fullName,
    String? email,
    String? phone,
    String? address,
    double? latitude,
    double? longitude,
    String? profileImagePath,
  }) => repository.updateProfile(
    fullName: fullName,
    email: email,
    phone: phone,
    address: address,
    latitude: latitude,
    longitude: longitude,
    profileImagePath: profileImagePath,
  );
}
