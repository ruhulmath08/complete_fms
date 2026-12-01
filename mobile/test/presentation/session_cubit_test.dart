import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/domain/result.dart';
import 'package:mobile/domain/use_cases/auth/sign_in/is_sign_in_use_case.dart';
import 'package:mobile/domain/use_cases/auth/sign_in/sign_out_use_case.dart';
import 'package:mobile/presentation/session/session_cubit.dart';

class _MockIsSignedInUseCase extends Mock implements IsSignedInUseCase {}

class _MockSignOut extends Mock implements SignOutUseCase {}

void main() {
  late _MockIsSignedInUseCase isSignedInUseCase;
  late _MockSignOut signOut;

  setUp(() {
    isSignedInUseCase = _MockIsSignedInUseCase();
    signOut = _MockSignOut();
  });

  blocTest<SessionCubit, bool>(
    'bootstrap emits signed-in when the use case reports a session',
    build: () {
      when(() => isSignedInUseCase()).thenAnswer((_) async => true);
      return SessionCubit(isSignedInUseCase, signOut);
    },
    act: (cubit) => cubit.bootstrap(),
    expect: () => [true],
  );

  blocTest<SessionCubit, bool>(
    'signOut clears session state',
    build: () {
      when(() => signOut()).thenAnswer((_) async => const Success(Unit.value));
      return SessionCubit(isSignedInUseCase, signOut)..markSignedIn();
    },
    act: (cubit) => cubit.signOut(),
    expect: () => [false],
    verify: (_) {
      verify(() => signOut()).called(1);
    },
  );
}
