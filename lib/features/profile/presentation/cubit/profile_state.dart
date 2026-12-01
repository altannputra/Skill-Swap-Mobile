import 'package:equatable/equatable.dart';
import '../../domain/entities/user_profile.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final UserProfile profile;
  final bool isSubmittingSkill;
  final String? successMessage;
  final String? errorMessage;

  const ProfileLoaded({
    required this.profile,
    this.isSubmittingSkill = false,
    this.successMessage,
    this.errorMessage,
  });

  ProfileLoaded copyWith({
    UserProfile? profile,
    bool? isSubmittingSkill,
    String? successMessage,
    String? errorMessage,
  }) {
    return ProfileLoaded(
      profile: profile ?? this.profile,
      isSubmittingSkill: isSubmittingSkill ?? this.isSubmittingSkill,
      successMessage: successMessage,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        profile,
        isSubmittingSkill,
        successMessage,
        errorMessage,
      ];
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);

  @override
  List<Object?> get props => [message];
}
