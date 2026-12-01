part of 'sign_up_bloc.dart';

sealed class SignUpEvent {
  const SignUpEvent();
}

final class SignUpSubmitted extends SignUpEvent {
  const SignUpSubmitted(this.params);

  final SignUpParamsEntity params;
}
