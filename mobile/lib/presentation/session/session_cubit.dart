import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/use_cases/auth/sign_in/is_sign_in_use_case.dart';
import 'package:mobile/domain/use_cases/auth/sign_in/sign_out_use_case.dart';

class SessionCubit extends Cubit<bool> {
  SessionCubit(this.isSignedInUseCase, this.signOutUseCase) : super(false);

  final IsSignedInUseCase isSignedInUseCase;
  final SignOutUseCase signOutUseCase;

  Future<void> bootstrap() async {
    emit(await isSignedInUseCase());
  }

  void markSignedIn() => emit(true);

  Future<void> signOut() async {
    await signOutUseCase(); // Result ignored: always clear local session state
    emit(false);
  }
}
