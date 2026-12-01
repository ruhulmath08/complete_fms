import 'package:mobile/domain/repositories/auth/auth_repository.dart';

class IsSignedInUseCase {
  IsSignedInUseCase({required this.repository});

  final AuthRepository repository;

  Future<bool> call() => repository.isSignedIn;
}