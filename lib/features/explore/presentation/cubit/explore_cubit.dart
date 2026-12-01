import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/tutor_skill.dart';
import '../../domain/usecases/get_tutors_usecase.dart';
import 'explore_state.dart';

class ExploreCubit extends Cubit<ExploreState> {
  final GetTutorsUseCase _getTutors;

  ExploreCubit({required GetTutorsUseCase getTutors})
      : _getTutors = getTutors,
        super(ExploreInitial());

  SkillCategory _currentCategory = SkillCategory.semua;
  SkillProficiency? _currentProficiency;
  String _currentQuery = '';

  Future<void> loadTutors({
    SkillCategory? category,
    SkillProficiency? proficiency,
    String? query,
  }) async {
    if (category != null) _currentCategory = category;
    if (proficiency != null) _currentProficiency = proficiency;
    if (query != null) _currentQuery = query;

    emit(ExploreLoading());

    try {
      final tutors = await _getTutors(
        category: _currentCategory == SkillCategory.semua
            ? null
            : _currentCategory.label,
        query: _currentQuery.isEmpty ? null : _currentQuery,
        proficiency: _currentProficiency,
      );

      emit(ExploreLoaded(
        tutors: tutors,
        selectedCategory: _currentCategory,
        selectedProficiency: _currentProficiency,
        searchQuery: _currentQuery,
      ));
    } catch (e) {
      emit(ExploreError(e.toString()));
    }
  }

  void selectCategory(SkillCategory category) {
    _currentCategory = category;
    loadTutors();
  }

  void selectProficiency(SkillProficiency? proficiency) {
    if (_currentProficiency == proficiency) {
      _currentProficiency = null; // Toggle off
    } else {
      _currentProficiency = proficiency;
    }
    loadTutors();
  }

  void search(String query) {
    _currentQuery = query;
    loadTutors();
  }

  void clearSearch() {
    _currentQuery = '';
    loadTutors();
  }
}
