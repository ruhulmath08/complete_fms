part of 'profile_bloc.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.loading = true,
    this.saving = false,
    this.saved = false,
    this.clearLocalImage = false,
    this.applyProfile = false,
    this.errorMessage = '',
    this.profile,
    this.imageBytes,
    this.revision = 0,
  });

  final bool loading;
  final bool saving;
  final bool saved;
  final bool clearLocalImage;
  final bool applyProfile;
  final String errorMessage;
  final OwnerProfileEntity? profile;
  final Uint8List? imageBytes;
  final int revision;

  @override
  List<Object?> get props => [
    loading,
    saving,
    saved,
    clearLocalImage,
    applyProfile,
    errorMessage,
    profile,
    imageBytes,
    revision,
  ];

  ProfileState copyWith({
    bool? loading,
    bool? saving,
    bool? saved,
    bool? clearLocalImage,
    bool? applyProfile,
    String? errorMessage,
    bool clearError = false,
    OwnerProfileEntity? profile,
    bool replaceProfile = false,
    Uint8List? imageBytes,
    bool replaceImage = false,
  }) {
    return ProfileState(
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      saved: saved ?? this.saved,
      clearLocalImage: clearLocalImage ?? false,
      applyProfile: applyProfile ?? false,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
      profile: replaceProfile ? profile : (profile ?? this.profile),
      imageBytes: replaceImage ? imageBytes : this.imageBytes,
      revision: revision + 1,
    );
  }
}
