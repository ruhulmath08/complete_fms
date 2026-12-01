import 'package:mobile/domain/repositories/auth/auth_repository.dart';
import 'package:mobile/domain/result.dart';

class GetProfileImageBytesUseCase {
  GetProfileImageBytesUseCase({required this.repository});

  final AuthRepository repository;

  Future<Result<List<int>>> call() => repository.getProfileImageBytes();
}
