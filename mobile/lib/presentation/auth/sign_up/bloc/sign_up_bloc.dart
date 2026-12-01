import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/auth/sign_up_params_entity.dart';
import 'package:mobile/domain/use_cases/auth/sign_up_use_case.dart';

part 'sign_up_event.dart';

part 'sign_up_state.dart';

class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  SignUpBloc({required this.signUpUseCase})
    : super(const SignUpState(status: SignUpStatus.initial, errorMessage: '')) {
    on<SignUpSubmitted>(_onSubmitted);
  }

  final SignUpUseCase signUpUseCase;

  Future<void> _onSubmitted(
    SignUpSubmitted event,
    Emitter<SignUpState> emit,
  ) async {
    emit(state.copyWith(status: SignUpStatus.submitting, errorMessage: ''));
    final result = await signUpUseCase(event.params);
    result.when(
      success: (_) => emit(state.copyWith(status: SignUpStatus.success)),
      failure: (failure) => emit(
        state.copyWith(
          status: SignUpStatus.failed,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}
