import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/tmdb_repository.dart';
import 'search_event.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final TmdbRepository _repository;

  SearchBloc(this._repository) : super(const SearchState()) {
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchLoadMore>(_onLoadMore);
    on<SearchClear>(_onClear);
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    final trimmed = event.query.trim();
    if (trimmed.isEmpty) {
      emit(const SearchState(status: SearchStatus.initial));
      return;
    }

    emit(state.copyWith(
      status: SearchStatus.loading,
      query: trimmed,
      errorMessage: null,
    ));

    try {
      final response = await _repository.searchMovies(trimmed, page: 1);
      if (response.results.isEmpty) {
        emit(state.copyWith(
          status: SearchStatus.empty,
          query: trimmed,
          results: const [],
          currentPage: 1,
          totalPages: response.totalPages,
        ));
      } else {
        emit(state.copyWith(
          status: SearchStatus.loaded,
          query: trimmed,
          results: response.results,
          currentPage: response.page,
          totalPages: response.totalPages,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: SearchStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadMore(
    SearchLoadMore event,
    Emitter<SearchState> emit,
  ) async {
    if (state.isLoadingMore || !state.hasMore || state.query.isEmpty) return;

    emit(state.copyWith(isLoadingMore: true));
    try {
      final nextPage = state.currentPage + 1;
      final response =
          await _repository.searchMovies(state.query, page: nextPage);
      emit(state.copyWith(
        results: [...state.results, ...response.results],
        currentPage: response.page,
        totalPages: response.totalPages,
        isLoadingMore: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingMore: false,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onClear(SearchClear event, Emitter<SearchState> emit) {
    emit(const SearchState(status: SearchStatus.initial));
  }
}
