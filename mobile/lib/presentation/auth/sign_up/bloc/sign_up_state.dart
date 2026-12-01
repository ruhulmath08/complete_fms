part of 'sign_up_bloc.dart';

enum SignUpStatus { initial, submitting, failed, success }

class SignUpState extends Equatable {
  const SignUpState({required this.status, required this.errorMessage});

  final SignUpStatus status;
  final String errorMessage;

  @override
  List<Object?> get props => [status, errorMessage];

  SignUpState copyWith({SignUpStatus? status, String? errorMessage}) {
    return SignUpState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
