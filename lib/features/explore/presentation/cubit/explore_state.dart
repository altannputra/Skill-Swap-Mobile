import 'package:equatable/equatable.dart';
import '../../domain/entities/tutor_profile.dart';
import '../../domain/entities/tutor_skill.dart';

abstract class ExploreState extends Equatable {
  const ExploreState();

  @override
  List<Object?> get props => [];
}

class ExploreInitial extends ExploreState {}

class ExploreLoading extends ExploreState {}

class ExploreLoaded extends ExploreState {
  final List<TutorProfile> tutors;
  final SkillCategory selectedCategory;
  final SkillProficiency? selectedProficiency;
  final String searchQuery;

  const ExploreLoaded({
    required this.tutors,
    this.selectedCategory = SkillCategory.semua,
    this.selectedProficiency,
    this.searchQuery = '',
  });

  ExploreLoaded copyWith({
    List<TutorProfile>? tutors,
    SkillCategory? selectedCategory,
    SkillProficiency? Function()? selectedProficiency,
    String? searchQuery,
  }) {
    return ExploreLoaded(
      tutors: tutors ?? this.tutors,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedProficiency: selectedProficiency != null
          ? selectedProficiency()
          : this.selectedProficiency,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
        tutors,
        selectedCategory,
        selectedProficiency,
        searchQuery,
      ];
}

class ExploreError extends ExploreState {
  final String message;

  const ExploreError(this.message);

  @override
  List<Object?> get props => [message];
}
