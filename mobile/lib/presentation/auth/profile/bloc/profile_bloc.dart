import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/domain/entities/auth/owner_profile_entity.dart';
import 'package:mobile/domain/use_cases/auth/get_profile_image_bytes_use_case.dart';
import 'package:mobile/domain/use_cases/auth/get_profile_use_case.dart';
import 'package:mobile/domain/use_cases/auth/update_profile_use_case.dart';

part 'profile_event.dart';

part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({
    required this.getProfileUseCase,
    required this.getProfileImageBytesUseCase,
    required this.updateProfileUseCase,
  }) : super(const ProfileState()) {
    on<ProfileRequested>(_onRequested);
    on<ProfileSubmitted>(_onSubmitted);
  }

  final GetProfileUseCase getProfileUseCase;
  final GetProfileImageBytesUseCase getProfileImageBytesUseCase;
  final UpdateProfileUseCase updateProfileUseCase;

  Future<void> _onRequested(
    ProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(loading: true, clearError: true, saved: false));
    final profileResult = await getProfileUseCase();
    OwnerProfileEntity? profile;
    var error = '';
    profileResult.when(
      success: (value) => profile = value,
      failure: (failure) => error = failure.message,
    );
    if (profile == null) {
      emit(state.copyWith(loading: false, errorMessage: error));
      return;
    }

    final bytesResult = await getProfileImageBytesUseCase();
    Uint8List? bytes;
    bytesResult.when(
      success: (value) => bytes = Uint8List.fromList(value),
      failure: (failure) => error = failure.message,
    );
    if (bytes == null) {
      emit(state.copyWith(loading: false, errorMessage: error));
      return;
    }

    emit(
      state.copyWith(
        loading: false,
        clearError: true,
        profile: profile,
        replaceProfile: true,
        imageBytes: bytes,
        replaceImage: true,
        saved: false,
        applyProfile: true,
      ),
    );
  }

  Future<void> _onSubmitted(
    ProfileSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(saving: true, clearError: true, saved: false));
    final updatedResult = await updateProfileUseCase(
      fullName: event.fullName,
      email: event.email,
      phone: event.phone,
      address: event.address,
      latitude: event.latitude,
      longitude: event.longitude,
      profileImagePath: event.profileImagePath,
    );
    OwnerProfileEntity? updated;
    var error = '';
    updatedResult.when(
      success: (value) => updated = value,
      failure: (failure) => error = failure.message,
    );
    if (updated == null) {
      emit(state.copyWith(saving: false, errorMessage: error));
      return;
    }

    final bytesResult = await getProfileImageBytesUseCase();
    Uint8List? bytes;
    bytesResult.when(
      success: (value) => bytes = Uint8List.fromList(value),
      failure: (failure) => error = failure.message,
    );
    if (bytes == null) {
      emit(state.copyWith(saving: false, errorMessage: error, saved: false));
      return;
    }

    emit(
      state.copyWith(
        saving: false,
        clearError: true,
        profile: updated,
        replaceProfile: true,
        imageBytes: bytes,
        replaceImage: true,
        saved: true,
        clearLocalImage: true,
        applyProfile: true,
      ),
    );
  }
}
